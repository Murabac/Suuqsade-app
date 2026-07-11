import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/app.dart';
import 'package:suuqsade/providers/auth_provider.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  String _language = 'en';
  bool _isSaving = false;
  bool _initialized = false;
  String? _error;

  void _syncFromUser() {
    final user = ref.read(authProvider).user;
    if (user == null) return;
    _nameController.text = user.name;
    _addressController.text = user.deliveryAddress ?? '';
    _language = user.language;
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = ref.read(appLocalizationsProvider);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.nameRequired);
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).updateProfile(
            name: name,
            language: _language,
            deliveryAddress: _addressController.text.trim(),
          );
      if (mounted) {
        final updatedL10n = ref.read(appLocalizationsProvider);
        rootScaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(updatedL10n.profileUpdated)),
        );
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _logout() async {
    await ref.read(authProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(appLocalizationsProvider);
    final user = ref.watch(authProvider).user;

    if (user == null) {
      return Scaffold(body: LoadingState(message: l10n.loading));
    }

    if (!_initialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_initialized) {
          setState(_syncFromUser);
        }
      });
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Row(
              children: [
                const BrandLogoMark(size: 56),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '+${user.phoneNumber}',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: l10n.name),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(labelText: l10n.deliveryAddress),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey(_language),
              initialValue: _language,
              decoration: InputDecoration(labelText: l10n.language),
              items: [
                DropdownMenuItem(value: 'en', child: Text(l10n.english)),
                DropdownMenuItem(value: 'so', child: Text(l10n.somali)),
                DropdownMenuItem(value: 'ar', child: Text(l10n.arabic)),
              ],
              onChanged: (v) => setState(() => _language = v ?? 'en'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              ErrorBanner(message: _error!),
            ],
            const SizedBox(height: 20),
            PrimaryButton(
              label: l10n.saveChanges,
              isLoading: _isSaving,
              onPressed: _save,
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: _logout,
              child: Text(l10n.logOut),
            ),
          ],
        ),
      ),
    );
  }
}
