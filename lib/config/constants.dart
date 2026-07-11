import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF431475);
  static const primarySoft = Color(0xFFF3EAF9);
  static const background = Color(0xFFFFFFFF);
}

class OrderStatusColors {
  static const submitted = _StatusStyle(Color(0xFFF3F4F6), Color(0xFF6B7280));
  static const quoted = _StatusStyle(Color(0xFFFEF3C7), Color(0xFFB45309));
  static const paymentPending = _StatusStyle(Color(0xFFFEF3C7), Color(0xFFB45309));
  static const paymentConfirmed = _StatusStyle(Color(0xFFCCFBF1), Color(0xFF0F766E));
  static const ordered = _StatusStyle(Color(0xFFDBEAFE), Color(0xFF1D4ED8));
  static const shipped = _StatusStyle(Color(0xFFDBEAFE), Color(0xFF1D4ED8));
  static const delivered = _StatusStyle(Color(0xFFDCFCE7), Color(0xFF15803D));
  static const cancelled = _StatusStyle(Color(0xFFF3F4F6), Color(0xFF6B7280));

  static _StatusStyle forStatus(String status) {
    return switch (status) {
      'quoted' => quoted,
      'payment_pending' => paymentPending,
      'payment_confirmed' => paymentConfirmed,
      'ordered' => ordered,
      'shipped' => shipped,
      'delivered' => delivered,
      'cancelled' => cancelled,
      _ => submitted,
    };
  }
}

class _StatusStyle {
  const _StatusStyle(this.background, this.foreground);
  final Color background;
  final Color foreground;
}

const orderTimelineSteps = [
  ('submitted', 'Order Submitted'),
  ('quoted', 'Price Quoted'),
  ('payment_pending', 'Payment Pending'),
  ('payment_confirmed', 'Payment Confirmed'),
  ('ordered', 'Ordered from Store'),
  ('shipped', 'Shipped'),
  ('delivered', 'Delivered'),
];

const supportedLinkPattern = r'(shein\.com|amazon\.)';
