import 'package:go_router/go_router.dart';
import '../data/sections.dart';
import '../features/auth/login_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/home/categories_screen.dart';
import '../features/home/category_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/section_screen.dart';
import '../features/map/map_screen.dart';
import '../features/order/checkout_screen.dart';
import '../features/order/order_detail_screen.dart';
import '../features/order/orders_screen.dart';
import '../features/profile/about_screen.dart';
import '../features/profile/addresses_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/food_preferences_screen.dart';
import '../features/profile/help_screen.dart';
import '../features/profile/notification_settings_screen.dart';
import '../features/profile/payment_methods_screen.dart';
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
    GoRoute(path: '/categories', builder: (c, s) => const CategoriesScreen()),
    GoRoute(
      path: '/category/:name',
      builder: (c, s) => CategoryScreen(category: s.pathParameters['name']!),
    ),
    GoRoute(
      path: '/section/:type',
      builder: (c, s) => SectionScreen(
          section: StoreSection.values.byName(s.pathParameters['type']!)),
    ),
    GoRoute(
      path: '/store/:id',
      builder: (c, s) => StoreDetailScreen(storeId: s.pathParameters['id']!),
    ),
    GoRoute(path: '/profile/edit', builder: (c, s) => const EditProfileScreen()),
    GoRoute(
        path: '/profile/notifications',
        builder: (c, s) => const NotificationSettingsScreen()),
    GoRoute(path: '/profile/addresses', builder: (c, s) => const AddressesScreen()),
    GoRoute(path: '/profile/payment', builder: (c, s) => const PaymentMethodsScreen()),
    GoRoute(
        path: '/profile/preferences',
        builder: (c, s) => const FoodPreferencesScreen()),
    GoRoute(path: '/profile/help', builder: (c, s) => const HelpScreen()),
    GoRoute(path: '/profile/about', builder: (c, s) => const AboutScreen()),
    GoRoute(path: '/cart', builder: (c, s) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (c, s) => const CheckoutScreen()),
    GoRoute(
      path: '/order/:id',
      builder: (c, s) => OrderDetailScreen(orderId: s.pathParameters['id']!),
    ),
  ],
);
