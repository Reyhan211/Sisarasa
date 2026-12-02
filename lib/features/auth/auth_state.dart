import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers.dart';
import '../location/location_state.dart';
import '../notifications/notification_state.dart';
import '../profile/profile_state.dart';
import '../vendor/vendor_state.dart';

/// Status login. Router memakai ini untuk mengunci halaman yang butuh akun.
class AuthNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void signIn() => state = true;
  void signOut() => state = false;
}

final authProvider = NotifierProvider<AuthNotifier, bool>(AuthNotifier.new);

/// Keluar akun: kosongkan semua data milik pengguna supaya tidak bocor ke akun berikutnya.
void signOutAndReset(WidgetRef ref) {
  ref.read(authProvider.notifier).signOut();
  ref.invalidate(cartProvider);
  ref.invalidate(ordersProvider);
  ref.invalidate(favoritesProvider);
  ref.invalidate(storesProvider);
  ref.invalidate(notificationsProvider);
  ref.invalidate(locationProvider);
  ref.invalidate(profileProvider);
  ref.invalidate(settingsProvider);
  ref.invalidate(vendorProvider);
  ref.invalidate(searchQueryProvider);
  ref.invalidate(filterProvider);
}
