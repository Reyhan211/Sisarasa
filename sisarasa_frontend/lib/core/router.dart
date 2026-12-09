import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/sections.dart';
import '../features/auth/auth_state.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/otp_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/home/categories_screen.dart';
import '../features/home/category_screen.dart';
import '../features/home/home_screen.dart';
import '../features/home/section_screen.dart';
import '../features/legal/legal_screen.dart';
import '../features/legal/legal_texts.dart';
import '../features/map/map_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/vendor/vendor_edit_screen.dart';
import '../features/vendor/vendor_home_screen.dart';
import '../features/vendor/vendor_help_screen.dart';
import '../features/vendor/vendor_hours_screen.dart';
import '../features/vendor/vendor_location_screen.dart';
import '../features/vendor/vendor_order_detail_screen.dart';
import '../features/vendor/vendor_reviews_screen.dart';
import '../features/vendor/vendor_scan_screen.dart';
import '../features/vendor/vendor_package_screen.dart';
import '../features/vendor/vendor_register_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/order/checkout_screen.dart';
import '../features/order/order_detail_screen.dart';
import '../features/order/orders_screen.dart';
import '../features/profile/about_screen.dart';
import '../features/profile/addresses_screen.dart';
import '../features/profile/change_password_screen.dart';
import '../features/profile/edit_profile_screen.dart';
import '../features/profile/food_preferences_screen.dart';
import '../features/profile/help_screen.dart';
import '../features/profile/notification_settings_screen.dart';
import '../features/profile/payment_methods_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/shell/main_shell.dart';
import '../features/store/store_detail_screen.dart';

/// Router dibuat lewat provider supaya bisa membaca status login.
/// Halaman selain login/register/verifikasi email butuh akun; kalau logout otomatis kembali ke /login.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<bool>(ref.read(authProvider));
  ref.listen<bool>(authProvider, (_, next) => refresh.value = next);
  ref.onDispose(refresh.dispose);

  return GoRouter(
  initialLocation: '/splash',
  refreshListenable: refresh,
  redirect: (context, state) {
    final loggedIn = ref.read(authProvider);
    final loc = state.matchedLocation;
    final isPublic = loc == '/splash' ||
        loc == '/onboarding' ||
        loc == '/login' ||
        loc == '/register' ||
        loc == '/verify' ||
        loc == '/forgot-password' ||
        loc.startsWith('/legal/');
    if (!loggedIn && !isPublic) return '/login';
    if (loggedIn && (loc == '/login' || loc == '/register')) return '/home';
    return null;
  },
  routes: [
    GoRoute(
      path: '/legal/terms',
      builder: (c, s) =>
          const LegalScreen(title: 'Terms of Service', sections: termsSections),
    ),
    GoRoute(
      path: '/legal/privacy',
      builder: (c, s) =>
          const LegalScreen(title: 'Privacy Policy', sections: privacySections),
    ),
    GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (c, s) => const LoginScreen()),
    GoRoute(path: '/register', builder: (c, s) => const RegisterScreen()),
    GoRoute(
      path: '/forgot-password',
      builder: (c, s) =>
          ForgotPasswordScreen(initialEmail: s.extra is String ? s.extra as String : ''),
    ),
    GoRoute(
      path: '/verify',
      builder: (c, s) {
        final args = s.extra;
        return args is VerifyArgs ? OtpScreen(args: args) : const RegisterScreen();
      },
    ),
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
    GoRoute(
      path: '/verify-phone',
      builder: (c, s) {
        final args = s.extra;
        return args is VerifyArgs && args.isPhone
            ? OtpScreen(args: args)
            : const EditProfileScreen();
      },
    ),
    GoRoute(path: '/profile/edit', builder: (c, s) => const EditProfileScreen()),
    GoRoute(
        path: '/profile/password',
        builder: (c, s) => const ChangePasswordScreen()),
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
    GoRoute(path: '/vendor', builder: (c, s) => const VendorHomeScreen()),
    GoRoute(path: '/vendor/scan', builder: (c, s) => const VendorScanScreen()),
    GoRoute(path: '/vendor/reviews', builder: (c, s) => const VendorReviewsScreen()),
    GoRoute(path: '/vendor/help', builder: (c, s) => const VendorHelpScreen()),
    GoRoute(path: '/vendor/location', builder: (c, s) => const VendorLocationScreen()),
    GoRoute(path: '/vendor/hours', builder: (c, s) => const VendorHoursScreen()),
    GoRoute(
      path: '/vendor/order/:id',
      builder: (c, s) => VendorOrderDetailScreen(orderId: s.pathParameters['id']!),
    ),
    GoRoute(
        path: '/vendor/register',
        builder: (c, s) => const VendorRegisterScreen()),
    GoRoute(
        path: '/vendor/edit',
        builder: (c, s) => const VendorEditScreen()),
    GoRoute(
        path: '/vendor/package',
        builder: (c, s) => const VendorPackageScreen()),
    GoRoute(
      path: '/vendor/package/:id',
      builder: (c, s) => VendorPackageScreen(packageId: s.pathParameters['id']),
    ),
    GoRoute(path: '/notifications', builder: (c, s) => const NotificationsScreen()),
    GoRoute(path: '/cart', builder: (c, s) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (c, s) => const CheckoutScreen()),
    GoRoute(
      path: '/order/:id',
      builder: (c, s) => OrderDetailScreen(orderId: s.pathParameters['id']!),
    ),
  ],
  );
});
