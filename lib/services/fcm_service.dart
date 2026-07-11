import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/providers/auth_provider.dart';

/// Push notifications stub until Firebase is configured via `flutterfire configure`.
///
/// Week 3 wires the token endpoint; real FCM is enabled when firebase packages
/// and google-services.json are added.
class FcmService {
  FcmService(this._ref);

  final Ref _ref;

  Future<void> initialize() async {
    debugPrint('FCM: skipped (Firebase not configured yet)');
  }

  Future<void> syncToken() async {
    if (!_ref.read(authProvider).isAuthenticated) return;
    debugPrint('FCM: token sync skipped (Firebase not configured yet)');
  }
}

final fcmServiceProvider = Provider<FcmService>((ref) {
  return FcmService(ref);
});
