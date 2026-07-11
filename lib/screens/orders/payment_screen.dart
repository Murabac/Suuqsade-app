import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/models/public_settings.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/utils/ussd_launcher.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.orderId});

  final int orderId;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  String _selectedMethod = 'zaad';
  String? _copiedKey;
  bool _isSubmitting = false;
  String? _error;

  Future<void> _copy(String key, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    setState(() => _copiedKey = key);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copiedKey = null);
  }

  Future<void> _confirmPayment() async {
    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      await ref.read(orderRepositoryProvider).markPaymentSent(
            widget.orderId,
            method: _selectedMethod,
          );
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
    final l10n = ref.watch(appLocalizationsProvider);
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));
    final settingsAsync = ref.watch(publicSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(l10n.completePayment),
      ),
      body: orderAsync.when(
        loading: () => LoadingState(message: l10n.loading),
        error: (e, _) => ErrorState(
          title: l10n.couldNotLoadPayment,
          subtitle: e.toString(),
          retryLabel: l10n.retry,
          onRetry: () => ref.invalidate(orderDetailProvider(widget.orderId)),
        ),
        data: (order) {
          final settings = settingsAsync.maybeWhen(
            data: (s) => s,
            orElse: () => PublicSettings.fallback,
          );
          final amount = order.totalAmount ?? '\$0.00';
          final amountDigits = _amountDigits(order.totalAmount);

          final methods = [
            _PaymentMethodData(
              id: 'zaad',
              label: l10n.zaad,
              merchantNumber: settings.zaadMerchantNumber,
              accent: const Color(0xFF0F766E),
            ),
            _PaymentMethodData(
              id: 'edahab',
              label: l10n.edahab,
              merchantNumber: settings.edahabMerchantNumber,
              accent: const Color(0xFF1D4ED8),
            ),
          ];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                l10n.amountToSend,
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
              Text(
                l10n.choosePaymentMethod,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ...methods.map((method) {
                final ussd = buildUssdCode(
                  method: method.id,
                  merchantNumber: method.merchantNumber,
                  amountDigits: amountDigits,
                );
                final isSelected = _selectedMethod == method.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _PaymentMethodCard(
                    method: method,
                    ussd: ussd,
                    isSelected: isSelected,
                    copiedKey: _copiedKey,
                    l10n: l10n,
                    onSelect: () => setState(() => _selectedMethod = method.id),
                    onCopyUssd: () => _copy(method.id, ussd),
                    onDial: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final failMessage = l10n.couldNotDialUssd;
                      final result = await dialUssdWithSimPicker(
                        context: context,
                        ussd: ussd,
                        chooseSimTitle: l10n.chooseSim,
                        simSlotLabel: l10n.simSlotLabel,
                      );
                      if (result == DialUssdResult.failed && context.mounted) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(failMessage)),
                        );
                      }
                    },
                  ),
                );
              }),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.paymentInstructions(settings.paymentConfirmMinutes),
                  style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF374151)),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ErrorBanner(message: _error!),
              ],
              const SizedBox(height: 24),
              PrimaryButton(
                label: l10n.paymentSent,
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

class _PaymentMethodData {
  const _PaymentMethodData({
    required this.id,
    required this.label,
    required this.merchantNumber,
    required this.accent,
  });

  final String id;
  final String label;
  final String merchantNumber;
  final Color accent;
}

class _PaymentMethodCard extends StatelessWidget {
  const _PaymentMethodCard({
    required this.method,
    required this.ussd,
    required this.isSelected,
    required this.copiedKey,
    required this.l10n,
    required this.onSelect,
    required this.onCopyUssd,
    required this.onDial,
  });

  final _PaymentMethodData method;
  final String ussd;
  final bool isSelected;
  final String? copiedKey;
  final AppLocalizations l10n;
  final VoidCallback onSelect;
  final VoidCallback onCopyUssd;
  final VoidCallback onDial;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? method.accent.withValues(alpha: 0.08) : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onSelect,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? method.accent : const Color(0xFFF0F0F0),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: method.accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      method.label,
                      style: TextStyle(
                        color: method.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (isSelected)
                    Icon(Icons.check_circle, color: method.accent, size: 20),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.ussdCode,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade400,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ussd,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  _ActionChip(
                    icon: copiedKey == method.id ? Icons.check : Icons.copy,
                    label: copiedKey == method.id ? l10n.copied : l10n.copy,
                    onPressed: onCopyUssd,
                  ),
                  const SizedBox(width: 8),
                  _ActionChip(
                    icon: Icons.phone,
                    label: l10n.dial,
                    highlighted: true,
                    onPressed: onDial,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: TextButton.styleFrom(
        backgroundColor: highlighted ? AppColors.primary : AppColors.primarySoft,
        foregroundColor: highlighted ? Colors.white : AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}
