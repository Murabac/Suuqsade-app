import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/providers/auth_provider.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/services/fcm_service.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key, required this.phone});

  final String phone;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final l10n = ref.read(appLocalizationsProvider);
    final code = _codeController.text.trim();
    if (code.length < 4) {
      if (mounted) setState(() => _error = l10n.enterCode);
      return;
    }

    if (mounted) setState(() => _error = null);
    try {
      await ref.read(authProvider.notifier).verifyOtp(
            phone: widget.phone,
            code: code,
            name: _nameController.text.trim().isEmpty
                ? null
                : _nameController.text.trim(),
          );
      await ref.read(fcmServiceProvider).syncToken();
      if (!mounted) return;
      context.go('/');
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
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/login'),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.enterVerificationCode,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.sentTo(widget.phone),
                style: TextStyle(color: Colors.grey.shade500),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _codeController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 28, letterSpacing: 8, fontWeight: FontWeight.w700),
                decoration: const InputDecoration(
                  hintText: '123456',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(hintText: l10n.yourNameOptional),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                ErrorBanner(message: _error!),
              ],
              const Spacer(),
              PrimaryButton(
                label: l10n.verifySignIn,
                isLoading: isLoading,
                onPressed: _verify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
