import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/widgets/common_widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final notificationsAsync = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: notificationsAsync.maybeWhen(
                data: (items) {
                  final hasUnread = items.any((n) => n.isUnread);
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.notifications,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                        ),
                      ),
                      if (hasUnread)
                        TextButton(
                          onPressed: notifier.markAllAsRead,
                          child: Text(l10n.markAllAsRead),
                        ),
                    ],
                  );
                },
                orElse: () => Text(
                  l10n.notifications,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Expanded(
              child: notificationsAsync.when(
                loading: () => LoadingState(message: l10n.loading),
                error: (e, _) => ErrorState(
                  title: l10n.couldNotLoadNotifications,
                  subtitle: e.toString(),
                  retryLabel: l10n.retry,
                  onRetry: notifier.refresh,
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: Icons.notifications_none_outlined,
                      title: l10n.noNotifications,
                      subtitle: l10n.notificationsHint,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: notifier.refresh,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: items.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 4),
                      itemBuilder: (context, index) {
                        final n = items[index];
                        final time = _relativeTime(n.createdAt);

                        return Material(
                          color: n.isUnread
                              ? AppColors.primarySoft.withValues(alpha: 0.5)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              await notifier.markAsRead(n.id);
                              final orderId = n.orderId;
                              if (orderId != null && context.mounted) {
                                context.push('/orders/$orderId');
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _NotificationIcon(type: n.type),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          n.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          n.body,
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          time,
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (n.isUnread)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.only(top: 6),
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hr ago';
    return DateFormat('d MMM yyyy').format(time);
  }
}

class _NotificationIcon extends StatelessWidget {
  const _NotificationIcon({this.type});

  final String? type;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (type) {
      'quote' => (const Color(0xFFFEF3C7), Icons.request_quote_outlined),
      'ship' || 'shipped' => (const Color(0xFFDBEAFE), Icons.local_shipping_outlined),
      'payment' || 'confirm' => (const Color(0xFFCCFBF1), Icons.check_circle_outline),
      'deliver' || 'delivered' => (const Color(0xFFDCFCE7), Icons.inventory_2_outlined),
      _ => (const Color(0xFFF3F4F6), Icons.notifications_outlined),
    };

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, size: 18),
    );
  }
}
