import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/models/order.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/widgets/common_widgets.dart';
import 'package:suuqsade/widgets/product_detail_section.dart';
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
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _refreshOrderDetail());
  }

  void _refreshOrderDetail() {
    final order = ref.read(orderDetailProvider(widget.orderId)).valueOrNull;
    if (order != null && !order.isProductMetadataLoading) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }

    // ignore: unused_result
    ref.refresh(orderDetailProvider(widget.orderId));
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/my-orders'),
        ),
        title: Text(l10n.orderDetails),
      ),
      body: orderAsync.when(
        skipLoadingOnReload: true,
        loading: () => LoadingState(message: l10n.loading),
        error: (e, _) => ErrorState(
          title: l10n.couldNotLoadOrder,
          subtitle: e.toString(),
          retryLabel: l10n.retry,
          onRetry: () {
            // ignore: unused_result
            ref.refresh(orderDetailProvider(widget.orderId));
          },
        ),
        data: (order) => RefreshIndicator(
          onRefresh: () async {
            // ignore: unused_result
            await ref.refresh(orderDetailProvider(widget.orderId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order #${order.id}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ),
                  StatusPill(status: order.status, label: order.statusLabel),
                ],
              ),
              const SizedBox(height: 16),
              ProductDetailSection(order: order, l10n: l10n),
              const SizedBox(height: 16),
              OrderTimeline(currentStatus: order.status),
              if (order.status == 'quoted' || order.totalAmount != null)
                _QuoteCard(order: order, l10n: l10n),
              if (order.status == 'payment_pending') ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.paymentPendingHint,
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
              if (order.trackingNote != null && order.trackingNote!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _InfoCard(
                  title: l10n.trackingNoteLabel,
                  body: order.trackingNote!,
                ),
              ],
              if (order.deliveryAddress != null && order.deliveryAddress!.isNotEmpty) ...[
                const SizedBox(height: 12),
                _InfoCard(
                  title: l10n.deliveryAddress,
                  body: order.deliveryAddress!,
                ),
              ],
              const SizedBox(height: 20),
              if (order.canPay)
                PrimaryButton(
                  label: l10n.payNow,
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
  const _QuoteCard({required this.order, required this.l10n});

  final Order order;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final serviceFee = _serviceFeeAmount();
    final hasShipping = order.shippingFee != null;
    final showFinalTotal = hasShipping && order.finalTotal != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFF0F0F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.priceBreakdown,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (order.itemCost != null)
            _Row(label: l10n.itemCost, value: order.itemCost!),
          if (serviceFee != null)
            _Row(
              label: l10n.serviceFeeLabel(order.serviceFeePct ?? '10'),
              value: serviceFee,
            ),
          if (hasShipping)
            _Row(label: l10n.shippingCustoms, value: order.shippingFee!)
          else
            _Row(label: l10n.shippingCustoms, value: l10n.shippingOnDelivery),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                showFinalTotal ? l10n.amountPaid : l10n.totalDueNow,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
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
          if (showFinalTotal) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.finalTotal,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  order.finalTotal!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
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
