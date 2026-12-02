import '../features/map/map_screen.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/login_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/home/home_screen.dart';
import '../features/order/checkout_screen.dart';
import '../features/order/order_detail_screen.dart';
import '../features/order/orders_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/store/store_detail_screen.dart';

final router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
    StatefulShellRoute.indexedStack(
      builder: (c, s, shell) => MainShell(shell: shell),
            branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/map', builder: (c, s) => const MapScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/orders', builder: (c, s) => const OrdersScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/favorites', builder: (c, s) => const FavoritesScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
        ]),
      ],
    ),
    GoRoute(
      path: '/store/:id',
      builder: (c, s) => StoreDetailScreen(storeId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/checkout/:storeId/:packageId',
      builder: (c, s) => CheckoutScreen(
        storeId: s.pathParameters['storeId']!,
        packageId: s.pathParameters['packageId']!,
        qty: int.tryParse(s.uri.queryParameters['qty'] ?? '1') ?? 1,
      ),
    ),
    GoRoute(
      path: '/order/:id',
      builder: (c, s) => OrderDetailScreen(orderId: s.pathParameters['id']!),
    ),
  ],
);
