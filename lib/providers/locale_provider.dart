import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/l10n/app_localizations.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/services/storage_service.dart';

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier(ref.watch(storageServiceProvider));
});

final appLocalizationsProvider = Provider<AppLocalizations>((ref) {
  final locale = ref.watch(localeProvider);
  return AppLocalizations.of(locale);
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier(this._storage) : super(const Locale('en')) {
    _load();
  }

  final StorageService _storage;

  Future<void> _load() async {
    final code = await _storage.getLanguage();
    state = AppLocalizations.localeFromCode(code);
  }

  Future<void> setLanguage(String code) async {
    final locale = AppLocalizations.localeFromCode(code);
    await _storage.saveLanguage(code);
    state = locale;
  }
}
