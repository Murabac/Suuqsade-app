import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/models/order.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/widgets/common_widgets.dart';
import 'package:suuqsade/widgets/order_timeline.dart';
import 'package:suuqsade/widgets/status_pill.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      ref.invalidate(orderDetailProvider(widget.orderId));
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/my-orders'),
        ),
        title: const Text('Order details'),
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load order',
          subtitle: e.toString(),
        ),
        data: (order) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(orderDetailProvider(widget.orderId));
            await ref.read(orderDetailProvider(widget.orderId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${order.id}',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                        ),
                        Text(
                          order.displayName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  StatusPill(status: order.status, label: order.statusLabel),
                ],
              ),
              const SizedBox(height: 16),
              OrderTimeline(currentStatus: order.status),
              if (order.status == 'quoted' || order.totalAmount != null)
                _QuoteCard(order: order),
              if (order.status == 'payment_pending') ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Waiting for payment confirmation. Use the USSD code from the payment screen if needed.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
              if (order.trackingNote != null && order.trackingNote!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'Tracking note',
                  body: order.trackingNote!,
                ),
              ],
              if (order.deliveryAddress != null && order.deliveryAddress!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _InfoCard(
                  title: 'Delivery address',
                  body: order.deliveryAddress!,
                ),
              ],
              const SizedBox(height: 20),
              if (order.canPay)
                PrimaryButton(
                  label: 'Pay now',
                  onPressed: () => context.push('/orders/${order.id}/payment'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final serviceFee = _serviceFeeAmount();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFF0F0F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Breakdown',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (order.itemCost != null)
            _Row(label: 'Item cost', value: order.itemCost!),
          if (serviceFee != null)
            _Row(
              label: 'Service fee (${order.serviceFeePct ?? '10'}%)',
              value: serviceFee,
            ),
          if (order.shippingFee != null)
            _Row(label: 'Shipping & customs', value: order.shippingFee!),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
              Text(
                order.totalAmount ?? '—',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _serviceFeeAmount() {
    if (order.itemCost == null || order.serviceFeePct == null) return null;
    final item = double.tryParse(order.itemCost!.replaceAll('\$', ''));
    final pct = double.tryParse(order.serviceFeePct!);
    if (item == null || pct == null) return null;
    return '\$${(item * pct / 100).toStringAsFixed(2)}';
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFF0F0F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 8),
          Text(body, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        ],
      ),
    );
  }
}
