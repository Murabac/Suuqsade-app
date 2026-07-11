import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/models/order.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/widgets/common_widgets.dart';
import 'package:suuqsade/widgets/status_pill.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  OrderFilter _filter = OrderFilter.all;

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersProvider(_filter));

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                'My Orders',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: OrderFilter.values.map((f) {
                  final selected = _filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        f.name[0].toUpperCase() + f.name.substring(1),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : Colors.grey.shade600,
                        ),
                      ),
                      selected: selected,
                      onSelected: (_) => setState(() => _filter = f),
                      selectedColor: AppColors.primary,
                      backgroundColor: const Color(0xFFF3F4F6),
                      showCheckmark: false,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ordersAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => EmptyState(
                  icon: Icons.error_outline,
                  title: 'Could not load orders',
                  subtitle: e.toString(),
                ),
                data: (orders) {
                  if (orders.isEmpty) {
                    return EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'No orders here',
                      subtitle: _filter == OrderFilter.delivered
                          ? 'Delivered orders will appear here'
                          : 'Your orders will appear here',
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      ref.invalidate(ordersProvider(_filter));
                      await ref.read(ordersProvider(_filter).future);
                    },
                    child: _OrderList(orders: orders),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final widgets = <Widget>[];
    final renderedBatches = <String>{};

    for (final order in orders) {
      if (order.batchId != null) {
        if (renderedBatches.contains(order.batchId)) continue;
        renderedBatches.add(order.batchId!);
        final batch = orders.where((o) => o.batchId == order.batchId).toList();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primarySoft, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: AppColors.primarySoft,
                    child: Text(
                      'Submitted together · ${batch.length} items',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  ...batch.map((o) => _OrderTile(order: o, inBatch: true)),
                ],
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OrderTile(order: order, inBatch: false),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: widgets,
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.inBatch});

  final Order order;
  final bool inBatch;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat('d MMM yyyy').format(order.createdAt);

    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: () => context.go('/orders/${order.id}'),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: inBatch
                ? null
                : Border.all(color: const Color(0xFFF0F0F0)),
            borderRadius: inBatch ? null : BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFFD1D5DB)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.linkPreview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                    ),
                    Text(date, style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusPill(status: order.status, label: order.statusLabel),
                  const SizedBox(height: 4),
                  Icon(Icons.chevron_right, size: 16, color: Colors.grey.shade300),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
