import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/providers/auth_provider.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final l10n = ref.read(appLocalizationsProvider);
    final phone = _phoneController.text.trim();
    if (phone.length < 8) {
      if (mounted) setState(() => _error = l10n.invalidPhone);
      return;
    }

    if (mounted) setState(() => _error = null);
    try {
      await ref.read(authProvider.notifier).sendOtp(phone);
      if (!mounted) return;
      context.go('/otp?phone=${Uri.encodeComponent(phone)}');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = l10n.genericError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    final isLoading = ref.watch(authProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              const Center(child: BrandLogoMark(size: 72)),
              const SizedBox(height: 16),
              Center(child: BrandWordmark(height: 28)),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  l10n.welcomeTitle,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  l10n.welcomeSubtitle,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
              ),
              const SizedBox(height: 40),
              Text(
                l10n.phoneNumber,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _continue(),
                decoration: const InputDecoration(
                  hintText: '252634512345',
                  prefixText: '+',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ErrorBanner(message: _error!),
              ],
              const Spacer(),
              PrimaryButton(
                label: l10n.continueLabel,
                isLoading: isLoading,
                onPressed: _continue,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.otpDevHint,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
