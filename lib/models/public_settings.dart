class PublicSettings {
  const PublicSettings({
    required this.merchantNumber,
    required this.defaultServiceFeePct,
    required this.defaultShippingFee,
    required this.quoteResponseHours,
    required this.paymentConfirmMinutes,
  });

  final String merchantNumber;
  final String defaultServiceFeePct;
  final String defaultShippingFee;
  final String quoteResponseHours;
  final String paymentConfirmMinutes;

  factory PublicSettings.fromJson(Map<String, dynamic> json) {
    return PublicSettings(
      merchantNumber: json['merchant_number'] as String? ?? '0000000',
      defaultServiceFeePct:
          json['default_service_fee_pct']?.toString() ?? '10',
      defaultShippingFee:
          json['default_shipping_fee']?.toString() ?? '15.00',
      quoteResponseHours: json['quote_response_hours']?.toString() ?? '24',
      paymentConfirmMinutes:
          json['payment_confirm_minutes']?.toString() ?? '30',
    );
  }

  static const fallback = PublicSettings(
    merchantNumber: '0000000',
    defaultServiceFeePct: '10',
    defaultShippingFee: '15.00',
    quoteResponseHours: '24',
    paymentConfirmMinutes: '30',
  );
}

class PaginatedResponse<T> {
  const PaginatedResponse({required this.data, this.nextPageUrl});

  final List<T> data;
  final String? nextPageUrl;

  bool get hasMore => nextPageUrl != null && nextPageUrl!.isNotEmpty;
}
