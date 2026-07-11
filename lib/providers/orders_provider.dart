import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:suuqsade/models/notification.dart';
import 'package:suuqsade/models/order.dart';
import 'package:suuqsade/models/public_settings.dart';
import 'package:suuqsade/services/api_client.dart';

class OrderRepository {
  OrderRepository(this._api);

  final ApiClient _api;

  Future<PaginatedResponse<Order>> fetchOrders({
    String filter = 'all',
    int page = 1,
  }) async {
    return _api.get<PaginatedResponse<Order>>(
      '/orders',
      queryParameters: {'filter': filter, 'page': page},
      parser: (json) {
        final map = json as Map<String, dynamic>;
        final data = (map['data'] as List<dynamic>)
            .map((e) => Order.fromJson(e as Map<String, dynamic>))
            .toList();
        final links = map['links'] as Map<String, dynamic>?;
        return PaginatedResponse<Order>(
          data: data,
          nextPageUrl: links?['next'] as String?,
        );
      },
    );
  }

  Future<Order> fetchOrder(int id) async {
    return _api.get<Order>(
      '/orders/$id',
      parser: (json) => Order.fromJson(ApiClient.unwrapResource(json)),
    );
  }

  Future<Order> createOrder(
    String productLink, {
    String? productNote,
  }) async {
    final data = <String, dynamic>{'product_link': productLink};
    if (productNote != null) {
      data['product_note'] = productNote;
    }

    return _api.post<Order>(
      '/orders',
      data: data,
      parser: (json) => Order.fromJson(ApiClient.unwrapResource(json)),
    );
  }

  Future<List<Order>> createBatch(
    List<String> links, {
    List<String?>? notes,
  }) async {
    final data = <String, dynamic>{'links': links};
    if (notes != null) {
      data['notes'] = notes;
    }

    final result = await _api.post<dynamic>(
      '/orders/batch',
      data: data,
      parser: (json) => json,
    );

    final List<dynamic> list;
    if (result is Map<String, dynamic> && result['data'] is List) {
      list = result['data'] as List<dynamic>;
    } else if (result is List) {
      list = result;
    } else {
      list = const [];
    }

    return list
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Order> markPaymentSent(int orderId, {String method = 'zaad'}) async {
    return _api.post<Order>(
      '/orders/$orderId/payment-sent',
      data: {'method': method},
      parser: (json) => Order.fromJson(ApiClient.unwrapResource(json)),
    );
  }

  Future<Order> updateProductNote(int orderId, {String? productNote}) async {
    return _api.put<Order>(
      '/orders/$orderId/variant',
      data: {'product_note': productNote},
      parser: (json) => Order.fromJson(ApiClient.unwrapResource(json)),
    );
  }
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(apiClientProvider));
});

class SettingsRepository {
  SettingsRepository(this._api);

  final ApiClient _api;

  Future<PublicSettings> fetchPublicSettings() async {
    return _api.get<PublicSettings>(
      '/settings/public',
      parser: (json) => PublicSettings.fromJson(json as Map<String, dynamic>),
    );
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(apiClientProvider));
});

final publicSettingsProvider = FutureProvider<PublicSettings>((ref) async {
  try {
    return await ref.watch(settingsRepositoryProvider).fetchPublicSettings();
  } catch (_) {
    return PublicSettings.fallback;
  }
});

class NotificationRepository {
  NotificationRepository(this._api);

  final ApiClient _api;

  Future<PaginatedResponse<AppNotification>> fetchNotifications({int page = 1}) async {
    return _api.get<PaginatedResponse<AppNotification>>(
      '/notifications',
      queryParameters: {'page': page},
      parser: (json) {
        final map = json as Map<String, dynamic>;
        final data = (map['data'] as List<dynamic>)
            .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
            .toList();
        final links = map['links'] as Map<String, dynamic>?;
        return PaginatedResponse<AppNotification>(
          data: data,
          nextPageUrl: links?['next'] as String?,
        );
      },
    );
  }

  Future<AppNotification> markAsRead(int id) async {
    return _api.post<AppNotification>(
      '/notifications/$id/read',
      parser: (json) => AppNotification.fromJson(ApiClient.unwrapResource(json)),
    );
  }

  Future<void> markAllAsRead() async {
    await _api.postVoid('/notifications/read-all');
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(apiClientProvider));
});

enum OrderFilter { all, active, delivered }

extension OrderFilterX on OrderFilter {
  String get apiValue => name;
}

final ordersProvider =
    FutureProvider.family<List<Order>, OrderFilter>((ref, filter) async {
  final result =
      await ref.watch(orderRepositoryProvider).fetchOrders(filter: filter.apiValue);
  return result.data;
});

final orderDetailProvider =
    FutureProvider.family<Order, int>((ref, id) async {
  return ref.watch(orderRepositoryProvider).fetchOrder(id);
});

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, AsyncValue<List<AppNotification>>>((ref) {
  return NotificationsNotifier(ref.watch(notificationRepositoryProvider));
});

class NotificationsNotifier extends StateNotifier<AsyncValue<List<AppNotification>>> {
  NotificationsNotifier(this._repo) : super(const AsyncValue.loading()) {
    refresh();
  }

  final NotificationRepository _repo;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final result = await _repo.fetchNotifications();
      return result.data;
    });
  }

  Future<void> syncQuietly(List<AppNotification> notifications) async {
    state = AsyncValue.data(notifications);
  }

  Future<void> markAsRead(int id) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final index = current.indexWhere((n) => n.id == id);
    if (index == -1 || !current[index].isUnread) return;

    final previous = current;
    final optimistic = [...current];
    optimistic[index] = optimistic[index].copyWith(readAt: DateTime.now());
    state = AsyncValue.data(optimistic);

    try {
      final updated = await _repo.markAsRead(id);
      final synced = [...optimistic];
      synced[index] = updated;
      state = AsyncValue.data(synced);
    } catch (_) {
      state = AsyncValue.data(previous);
    }
  }

  Future<void> markAllAsRead() async {
    final current = state.valueOrNull;
    if (current == null || !current.any((n) => n.isUnread)) return;

    final previous = current;
    final now = DateTime.now();
    state = AsyncValue.data(
      current.map((n) => n.isUnread ? n.copyWith(readAt: now) : n).toList(),
    );

    try {
      await _repo.markAllAsRead();
    } catch (_) {
      state = AsyncValue.data(previous);
    }
  }
}

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.maybeWhen(
    data: (list) => list.where((n) => n.isUnread).length,
    orElse: () => 0,
  );
});
