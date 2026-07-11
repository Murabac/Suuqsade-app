import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/providers/auth_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/router/app_router.dart';
import 'package:suuqsade/services/system_notification_service.dart';

/// Polls for new in-app notifications and mirrors them to the phone status bar.
class NotificationWatcher extends ConsumerStatefulWidget {
  const NotificationWatcher({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NotificationWatcher> createState() => _NotificationWatcherState();
}

class _NotificationWatcherState extends ConsumerState<NotificationWatcher>
    with WidgetsBindingObserver {
  Timer? _timer;
  Set<int> _knownIds = {};
  bool _primed = false;
  bool _pollInFlight = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initializeNotifications());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ref.read(authProvider).isAuthenticated) {
        _startPolling();
      }
    });
  }

  Future<void> _initializeNotifications() async {
    await SystemNotificationService.instance.initialize(_handleNotificationTap);
  }

  void _handleNotificationTap(String? payload) {
    final context = rootNavigatorKey.currentContext;
    if (context == null || payload == null) {
      return;
    }

    if (payload.startsWith('order:')) {
      final orderId = payload.split(':').last;
      context.push('/orders/$orderId');
      return;
    }

    context.go('/notifications');
  }

  void _resetTracking() {
    _knownIds = {};
    _primed = false;
  }

  void _startPolling() {
    _timer?.cancel();
    unawaited(_poll());
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _poll());
  }

  Future<void> _poll() async {
    if (_pollInFlight || !ref.read(authProvider).isAuthenticated) {
      return;
    }

    _pollInFlight = true;
    try {
      final result = await ref.read(notificationRepositoryProvider).fetchNotifications();
      final notifications = result.data;

      await ref.read(notificationsProvider.notifier).syncQuietly(notifications);

      if (!_primed) {
        _knownIds = notifications.map((n) => n.id).toSet();
        _primed = true;
        return;
      }

      for (final notification in notifications) {
        if (!_knownIds.contains(notification.id) && notification.isUnread) {
          await SystemNotificationService.instance.show(notification);
        }
      }

      _knownIds = notifications.map((n) => n.id).toSet();
    } catch (_) {
      // Keep polling; the in-app screen still has manual retry.
    } finally {
      _pollInFlight = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && ref.read(authProvider).isAuthenticated) {
      unawaited(_poll());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (!next.isAuthenticated) {
        _resetTracking();
        _timer?.cancel();
        return;
      }

      if (previous?.isAuthenticated != true) {
        _resetTracking();
        _startPolling();
      }
    });

    return widget.child;
  }
}
