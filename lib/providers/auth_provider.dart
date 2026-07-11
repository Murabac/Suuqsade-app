import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/models/user.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/services/api_client.dart';
import 'package:suuqsade/services/storage_service.dart';

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiClient _api;
  final StorageService _storage;

  Future<void> sendOtp(String phoneNumber) async {
    await _api.postVoid(
      '/auth/send-otp',
      data: {'phone_number': phoneNumber},
    );
    await _storage.savePhone(phoneNumber);
  }

  Future<User> verifyOtp({
    required String phoneNumber,
    required String code,
    String? name,
  }) async {
    final result = await _api.post<Map<String, dynamic>>(
      '/auth/verify-otp',
      data: {
        'phone_number': phoneNumber,
        'code': code,
        if (name != null && name.isNotEmpty) 'name': name,
      },
      parser: (json) => json as Map<String, dynamic>,
    );

    final token = result['token'] as String;
    await _storage.saveToken(token);
    await _storage.savePhone(phoneNumber);

    return User.fromJson(result['user'] as Map<String, dynamic>);
  }

  Future<User> fetchProfile() async {
    return _api.get<User>(
      '/user',
      parser: (json) => User.fromJson(ApiClient.unwrapResource(json)),
    );
  }

  Future<User> updateProfile({
    String? name,
    String? language,
    String? deliveryAddress,
  }) async {
    return _api.put<User>(
      '/user',
      data: {
        if (name != null) 'name': name,
        if (language != null) 'language': language,
        if (deliveryAddress != null) 'delivery_address': deliveryAddress,
      },
      parser: (json) => User.fromJson(ApiClient.unwrapResource(json)),
    );
  }

  Future<void> logout() async {
    try {
      await _api.postVoid('/auth/logout');
    } finally {
      await _storage.clearAll();
    }
  }

  Future<void> registerFcmToken(String token) async {
    await _api.postVoid(
      '/user/fcm-token',
      data: {'fcm_token': token},
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(storageServiceProvider),
  );
});

class AuthState {
  const AuthState({
    this.user,
    this.isLoading = false,
    this.isInitialized = false,
  });

  final User? user;
  final bool isLoading;
  final bool isInitialized;

  bool get isAuthenticated => user != null;

  AuthState copyWith({
    User? user,
    bool? isLoading,
    bool? isInitialized,
    bool clearUser = false,
  }) {
    return AuthState(
      user: clearUser ? null : (user ?? this.user),
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._repo, this._storage, this._locale) : super(const AuthState()) {
    _bootstrap();
  }

  final AuthRepository _repo;
  final StorageService _storage;
  final LocaleNotifier _locale;

  Future<void> _bootstrap() async {
    final token = await _storage.getToken();
    if (token == null) {
      state = state.copyWith(isInitialized: true);
      return;
    }

    try {
      final user = await _repo.fetchProfile();
      await _locale.setLanguage(user.language);
      state = state.copyWith(user: user, isInitialized: true);
    } catch (_) {
      await _storage.clearAll();
      state = state.copyWith(isInitialized: true, clearUser: true);
    }
  }

  Future<void> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true);
    try {
      await _repo.sendOtp(phone);
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<User> verifyOtp({
    required String phone,
    required String code,
    String? name,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _repo.verifyOtp(
        phoneNumber: phone,
        code: code,
        name: name,
      );
      await _locale.setLanguage(user.language);
      state = state.copyWith(user: user);
      return user;
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> refreshProfile() async {
    final user = await _repo.fetchProfile();
    state = state.copyWith(user: user);
  }

  Future<void> updateProfile({
    String? name,
    String? language,
    String? deliveryAddress,
  }) async {
    final user = await _repo.updateProfile(
      name: name,
      language: language,
      deliveryAddress: deliveryAddress,
    );
    if (language != null) {
      await _locale.setLanguage(language);
    }
    state = state.copyWith(user: user);
  }

  Future<void> logout() async {
    await _repo.logout();
    state = state.copyWith(clearUser: true);
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(storageServiceProvider),
    ref.watch(localeProvider.notifier),
  );
});
