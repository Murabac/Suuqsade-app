import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:suuqsade/models/notification.dart';

typedef NotificationTapHandler = void Function(String? payload);

class SystemNotificationService {
  SystemNotificationService._();

  static final SystemNotificationService instance = SystemNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'suuqsade_orders';
  static const _channelName = 'Order updates';
  static const _channelDescription = 'Updates about your Suuqsade orders';

  Future<void> initialize(NotificationTapHandler onTap) async {
    if (kIsWeb || _initialized) {
      return;
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      const InitializationSettings(android: androidSettings),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    const channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.high,
    );
    await androidPlugin?.createNotificationChannel(channel);

    _initialized = true;
  }

  Future<void> show(AppNotification notification) async {
    if (kIsWeb || !_initialized) {
      return;
    }

    final payload = notification.orderId != null
        ? 'order:${notification.orderId}'
        : 'notifications';

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDescription,
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );

    await _plugin.show(
      notification.id,
      notification.title,
      notification.body,
      details,
      payload: payload,
    );
  }
}
