class OrderStatusHistoryEntry {
  const OrderStatusHistoryEntry({
    required this.status,
    required this.statusLabel,
    required this.createdAt,
  });

  final String status;
  final String statusLabel;
  final DateTime createdAt;

  factory OrderStatusHistoryEntry.fromJson(Map<String, dynamic> json) {
    return OrderStatusHistoryEntry(
      status: json['status'] as String,
      statusLabel: json['status_label'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class Order {
  const Order({
    required this.id,
    required this.productLink,
    this.productNote,
    required this.status,
    required this.statusLabel,
    this.batchId,
    this.itemCost,
    this.serviceFeePct,
    this.shippingFee,
    this.totalAmount,
    this.deliveryAddress,
    this.trackingNote,
    required this.createdAt,
    this.statusHistory = const [],
  });

  final int id;
  final String productLink;
  final String? productNote;
  final String status;
  final String statusLabel;
  final String? batchId;
  final String? itemCost;
  final String? serviceFeePct;
  final String? shippingFee;
  final String? totalAmount;
  final String? deliveryAddress;
  final String? trackingNote;
  final DateTime createdAt;
  final List<OrderStatusHistoryEntry> statusHistory;

  bool get canPay => status == 'quoted';
  bool get isActive =>
      status != 'delivered' && status != 'cancelled';

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      productLink: json['product_link'] as String,
      productNote: json['product_note'] as String?,
      status: json['status'] as String,
      statusLabel: json['status_label'] as String,
      batchId: json['batch_id'] as String?,
      itemCost: json['item_cost'] as String?,
      serviceFeePct: json['service_fee_pct']?.toString(),
      shippingFee: json['shipping_fee'] as String?,
      totalAmount: json['total_amount'] as String?,
      deliveryAddress: json['delivery_address'] as String?,
      trackingNote: json['tracking_note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      statusHistory: (json['status_history'] as List<dynamic>?)
              ?.map((e) =>
                  OrderStatusHistoryEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  String get displayName {
    try {
      final uri = Uri.parse(productLink);
      final path = uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
      if (path != null && path.length > 3) {
        return path.replaceAll('-', ' ').replaceAll('_', ' ');
      }
    } catch (_) {}
    return 'Order #$id';
  }

  String get linkPreview {
    return productLink
        .replaceFirst(RegExp(r'^https?://(www\.)?'), '')
        .split('?')
        .first;
  }
}

extension _LastOrNull<E> on Iterable<E> {
  E? get lastOrNull {
    if (isEmpty) return null;
    return last;
  }
}
