import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/config/constants.dart';
import 'package:suuqsade/providers/locale_provider.dart';
import 'package:suuqsade/providers/orders_provider.dart';
import 'package:suuqsade/screens/home/home_screen.dart';
import 'package:suuqsade/screens/notifications/notifications_screen.dart';
import 'package:suuqsade/screens/orders/orders_screen.dart';
import 'package:suuqsade/screens/profile/profile_screen.dart';
import 'package:suuqsade/screens/trending/trending_screen.dart';

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ref.watch(appLocalizationsProvider);
    final unread = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Directionality(
        textDirection: TextDirection.ltr,
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: navigationShell.goBranch,
          backgroundColor: Colors.white,
          indicatorColor: AppColors.primarySoft,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home, color: AppColors.primary),
              label: l10n.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              selectedIcon: const Icon(Icons.inventory_2, color: AppColors.primary),
              label: l10n.navOrders,
            ),
            NavigationDestination(
              icon: const Icon(Icons.trending_up_outlined),
              selectedIcon: const Icon(Icons.trending_up, color: AppColors.primary),
              label: l10n.navTrending,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.notifications_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const Icon(Icons.notifications, color: AppColors.primary),
              ),
              label: l10n.navAlerts,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person, color: AppColors.primary),
              label: l10n.navProfile,
            ),
          ],
        ),
      ),
    );
  }
}

List<Widget> mainTabScreens = const [
  HomeScreen(),
  OrdersScreen(),
  TrendingScreen(),
  NotificationsScreen(),
  ProfileScreen(),
];
