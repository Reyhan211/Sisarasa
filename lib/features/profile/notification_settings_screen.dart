import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(settingsProvider).notifications;
    final notifier = ref.read(settingsProvider.notifier);

    Widget sw(String key, IconData icon, String title, String sub, {Color? color}) =>
        SwitchSettingTile(
          icon: icon,
          title: title,
          subtitle: sub,
          color: color ?? AppColors.primary,
          value: n[key] ?? false,
          onChanged: (v) => notifier.setNotification(key, v),
        );

    return SubPage(
      title: 'Notifications',
      children: [
        SettingsGroup(title: 'Push notifications', children: [
          sw('orders', Icons.receipt_long_outlined, 'Order updates',
              'Payment confirmation and order status'),
          sw('pickup', Icons.alarm, 'Pickup reminders',
              'A heads-up before your pickup window ends',
              color: AppColors.accent),
          sw('nearby', Icons.storefront_outlined, 'Nearby deals',
              'New surplus food from stores around you',
              color: const Color(0xFF2563EB)),
          sw('promo', Icons.local_offer_outlined, 'Promos & offers',
              'Coupons and special discounts',
              color: const Color(0xFF7C3AED)),
        ]),
        const SizedBox(height: 20),
        SettingsGroup(title: 'Email', children: [
          sw('email', Icons.mail_outline, 'Newsletter',
              'Tips and news about fighting food waste',
              color: const Color(0xFF0891B2)),
        ]),
      ],
    );
  }
}
