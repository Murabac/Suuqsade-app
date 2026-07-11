import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:suuqsade/providers/auth_provider.dart';
import 'package:suuqsade/screens/auth/login_screen.dart';
import 'package:suuqsade/screens/auth/otp_screen.dart';
import 'package:suuqsade/screens/home/multi_order_screen.dart';
import 'package:suuqsade/screens/orders/order_confirm_screen.dart';
import 'package:suuqsade/screens/orders/order_detail_screen.dart';
import 'package:suuqsade/screens/orders/payment_screen.dart';
import 'package:suuqsade/screens/shell/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthRefreshListenable(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    refreshListenable: authListenable,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      if (!auth.isInitialized) return null;

      final isLoggedIn = auth.isAuthenticated;
      final path = state.uri.path;
      final isAuthRoute = path == '/login' || path.startsWith('/otp');

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/otp',
        builder: (_, state) {
          final phone = state.uri.queryParameters['phone'] ?? '';
          return OtpScreen(phone: phone);
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, __, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (_, __) => mainTabScreens[0]),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/my-orders', builder: (_, __) => mainTabScreens[1]),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/trending', builder: (_, __) => mainTabScreens[2]),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/notifications',
                builder: (_, __) => mainTabScreens[3],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/profile', builder: (_, __) => mainTabScreens[4]),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/multi-order',
        builder: (_, state) => MultiOrderScreen(
          initialLink: state.uri.queryParameters['link'],
        ),
      ),
      GoRoute(
        path: '/orders/:id/confirm',
        builder: (_, state) => OrderConfirmScreen(
          orderId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/orders/:id/payment',
        builder: (_, state) => PaymentScreen(
          orderId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/orders/:id',
        builder: (_, state) => OrderDetailScreen(
          orderId: int.parse(state.pathParameters['id']!),
        ),
      ),
    ],
  );
});

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}
