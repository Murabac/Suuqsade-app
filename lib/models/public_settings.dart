class PublicSettings {
  const PublicSettings({
    required this.zaadMerchantNumber,
    required this.edahabMerchantNumber,
    required this.defaultServiceFeePct,
    required this.defaultShippingFee,
    required this.quoteResponseHours,
    required this.paymentConfirmMinutes,
  });

  final String zaadMerchantNumber;
  final String edahabMerchantNumber;
  final String defaultServiceFeePct;
  final String defaultShippingFee;
  final String quoteResponseHours;
  final String paymentConfirmMinutes;

  factory PublicSettings.fromJson(Map<String, dynamic> json) {
    return PublicSettings(
      zaadMerchantNumber:
          json['zaad_merchant_number'] as String? ??
          json['merchant_number'] as String? ??
          '487960',
      edahabMerchantNumber:
          json['edahab_merchant_number'] as String? ?? '19272',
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
    zaadMerchantNumber: '487960',
    edahabMerchantNumber: '19272',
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
