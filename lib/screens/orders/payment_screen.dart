import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/models/public_settings.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  bool _copiedNum = false;
  bool _copiedUssd = false;
  bool _isSubmitting = false;
  String? _error;

  Future<void> _copy(String text, {required bool ussd}) async {
    await Clipboard.setData(ClipboardData(text: text));
    setState(() {
      if (ussd) {
        _copiedUssd = true;
        _copiedNum = false;
      } else {
        _copiedNum = true;
        _copiedUssd = false;
      }
    });
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _copiedNum = false;
        _copiedUssd = false;
      });
    }
  }

  Future<void> _confirmPayment() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await ref.read(orderRepositoryProvider).markPaymentSent(widget.orderId);
      ref.invalidate(orderDetailProvider(widget.orderId));
      ref.invalidate(ordersProvider);
      if (mounted) context.go('/orders/${widget.orderId}');
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _amountDigits(String? formatted) {
    if (formatted == null) return '0';
    return formatted.replaceAll(RegExp(r'[^\d.]'), '');
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));
    final settingsAsync = ref.watch(publicSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Complete Payment'),
      ),
      body: orderAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline,
          title: 'Could not load payment details',
          subtitle: e.toString(),
        ),
        data: (order) {
          final settings = settingsAsync.maybeWhen(
            data: (s) => s,
            orElse: () => PublicSettings.fallback,
          );
          final merchant = settings.merchantNumber;
          final amount = order.totalAmount ?? '\$0.00';
          final amountDigits = _amountDigits(order.totalAmount);
          final ussd = '*883*$merchant*$amountDigits#';

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 8),
              Text(
                'AMOUNT TO SEND',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade400,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                amount,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 24),
              _CopyCard(
                title: 'Merchant number',
                value: merchant,
                copied: _copiedNum,
                onCopy: () => _copy(merchant, ussd: false),
              ),
              const SizedBox(height: 12),
              _CopyCard(
                title: 'USSD dial string',
                value: ussd,
                copied: _copiedUssd,
                monospace: true,
                onCopy: () => _copy(ussd, ussd: true),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF374151)),
                    children: [
                      const TextSpan(
                        text: 'Dial the USSD code above using ',
                      ),
                      TextSpan(
                        text: 'ZAAD',
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                      const TextSpan(text: ' or '),
                      TextSpan(
                        text: 'eDahab',
                        style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                      TextSpan(
                        text:
                            ' to complete your payment. Send the exact amount shown.\n\nWe\'ll confirm within ${settings.paymentConfirmMinutes} minutes and notify you.',
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ErrorBanner(message: _error!),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'I\'ve sent the payment',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _confirmPayment,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CopyCard extends StatelessWidget {
  const _CopyCard({
    required this.title,
    required this.value,
    required this.copied,
    required this.onCopy,
    this.monospace = false,
  });

  final String title;
  final String value;
  final bool copied;
  final VoidCallback onCopy;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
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
            title.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade400,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    fontFamily: monospace ? 'monospace' : null,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onCopy,
                icon: Icon(copied ? Icons.check : Icons.copy, size: 16),
                label: Text(copied ? 'Copied!' : 'Copy'),
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
