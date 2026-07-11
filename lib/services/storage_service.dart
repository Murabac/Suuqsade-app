import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static const _tokenKey = 'auth_token';
  static const _phoneKey = 'phone_number';
  static const _languageKey = 'app_language';

  Future<String?> getToken() async => _prefs.getString(_tokenKey);

  Future<void> saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  Future<void> clearToken() async {
    await _prefs.remove(_tokenKey);
  }

  Future<void> savePhone(String phone) async {
    await _prefs.setString(_phoneKey, phone);
  }

  Future<String?> getPhone() async => _prefs.getString(_phoneKey);

  Future<void> saveLanguage(String code) async {
    await _prefs.setString(_languageKey, code);
  }

  Future<String?> getLanguage() async => _prefs.getString(_languageKey);

  Future<void> clearAll() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_phoneKey);
  }
}
