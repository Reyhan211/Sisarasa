import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../auth/auth_state.dart';
import '../auth/otp_screen.dart';
import '../notifications/notifications_screen.dart';
import '../vendor/vendor_state.dart';
import 'account_privacy.dart';
import 'profile_state.dart';
import 'profile_widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const _inviteCode = 'SISA-7K2Q';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider);
    final orders =
        ref.watch(myOrdersProvider).where((o) =>
        o.status == OrderStatus.paid || o.status == OrderStatus.completed);

    final meals = orders.fold<int>(0, (s, o) => s + o.qty);
    final saved = orders.fold<int>(
        0, (s, o) => s + (o.package.normalPrice - o.package.promoPrice) * o.qty);
    final co2 = meals * 2.5; // estimasi: ±2,5 kg CO₂ per paket makanan

    final vendor = ref.watch(vendorProvider);
    final notifOn = settings.notifications.values.where((v) => v).length;
    final diets = settings.diets.toList()..sort();

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // ---------- Header ----------
        Container(
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.paddingOf(context).top + 16, 20, 20),
          decoration: const BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(
                child: Text('Account',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              ),
              const NotificationBell(),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              GestureDetector(
                onTap: () => context.push('/profile/edit'),
                child: Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(profile.initial,
                      style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  _LevelChip(meals: meals),
                ]),
              ),
              _RoundButton(
                icon: Icons.edit_outlined,
                onTap: () => context.push('/profile/edit'),
              ),
            ]),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: _StatCard(value: '$meals', label: 'Meals saved')),
              const SizedBox(width: 10),
              Expanded(
                  child: _StatCard(value: rupiah(saved), label: 'Money saved')),
              const SizedBox(width: 10),
              Expanded(
                  child: _StatCard(value: '${co2.toStringAsFixed(co2 % 1 == 0 ? 0 : 1)} kg',
                      label: 'CO₂ avoided')),
            ]),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (!profile.canOrder) ...[
              PhoneNoticeCard(
                unverified: profile.phone.isNotEmpty,
                onTap: () => profile.phone.isNotEmpty
                    ? context.push('/verify-phone',
                        extra: VerifyArgs.phone(phone: profile.phone))
                    : context.push('/profile/edit'),
              ),
              const SizedBox(height: 16),
            ],
            // ---------- Invite ----------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Row(children: [
                const Text('🎁', style: TextStyle(fontSize: 30)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Invite friends',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    SizedBox(height: 2),
                    Text('Share your code and help rescue more food together.',
                        style: TextStyle(
                            fontSize: 12.5, color: AppColors.textSecondary)),
                  ]),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () {
                    Clipboard.setData(const ClipboardData(text: _inviteCode));
                    showSnack(context, 'Invite code copied');
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFED7AA)),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(_inviteCode,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.accent)),
                      SizedBox(width: 6),
                      Icon(Icons.copy_rounded, size: 14, color: AppColors.accent),
                    ]),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 24),

            // ---------- Account ----------
            SettingsGroup(title: 'My account', children: [
              SettingsTile(
                icon: Icons.person_outline,
                title: 'Edit profile',
                onTap: () => context.push('/profile/edit'),
              ),
              SettingsTile(
                icon: Icons.lock_outline,
                color: const Color(0xFF0891B2),
                title: 'Change password',
                onTap: () => context.push('/profile/password'),
              ),
              SettingsTile(
                icon: Icons.location_on_outlined,
                color: const Color(0xFF2563EB),
                title: 'Saved addresses',
                subtitle: settings.defaultAddress?.label ?? 'No address yet',
                onTap: () => context.push('/profile/addresses'),
              ),
              SettingsTile(
                icon: Icons.account_balance_wallet_outlined,
                color: const Color(0xFF7C3AED),
                title: 'Payment methods',
                value: settings.defaultPayment,
                onTap: () => context.push('/profile/payment'),
              ),
            ]),
            const SizedBox(height: 20),

            // ---------- Preferences ----------
            SettingsGroup(title: 'Preferences', children: [
              SettingsTile(
                icon: Icons.notifications_none,
                color: AppColors.accent,
                title: 'Notifications',
                value: notifOn == 0 ? 'Off' : '$notifOn on',
                onTap: () => context.push('/profile/notifications'),
              ),
              SettingsTile(
                icon: Icons.restaurant_menu,
                title: 'Food preferences',
                subtitle: diets.isEmpty
                    ? 'Within ${settings.radiusKm.round()} km'
                    : '${diets.join(', ')} • ${settings.radiusKm.round()} km',
                onTap: () => context.push('/profile/preferences'),
              ),
              SettingsTile(
                icon: Icons.language,
                color: const Color(0xFF0891B2),
                title: 'Language',
                value: settings.language,
                onTap: () => showSnack(context,
                    'Bahasa Indonesia is coming soon. English is used for now.'),
              ),
            ]),
            const SizedBox(height: 20),

            // ---------- Vendor ----------
            SettingsGroup(title: 'Sell on SisaRasa', children: [
              switch (vendor.status) {
                VendorStatus.none => SettingsTile(
                    icon: Icons.storefront_outlined,
                    title: 'Become a vendor',
                    subtitle: 'Sell your surplus food to nearby customers',
                    onTap: () => context.push('/vendor/register'),
                  ),
                VendorStatus.pending => SettingsTile(
                    icon: Icons.hourglass_top_rounded,
                    color: AppColors.accent,
                    title: 'Vendor application',
                    value: 'Under review',
                    onTap: () => context.push('/vendor'),
                  ),
                VendorStatus.rejected => SettingsTile(
                    icon: Icons.report_gmailerrorred_outlined,
                    color: AppColors.error,
                    title: 'Vendor application',
                    value: 'Action needed',
                    onTap: () => context.push('/vendor'),
                  ),
                VendorStatus.approved => SettingsTile(
                    icon: Icons.storefront,
                    title: 'Vendor dashboard',
                    subtitle: vendor.profile?.storeName,
                    onTap: () => context.push('/vendor'),
                  ),
              },
            ]),
            const SizedBox(height: 20),

            // ---------- Support ----------
            SettingsGroup(title: 'Support', children: [
              SettingsTile(
                icon: Icons.help_outline,
                color: const Color(0xFF2563EB),
                title: 'Help center',
                onTap: () => context.push('/profile/help'),
              ),
              SettingsTile(
                icon: Icons.star_outline_rounded,
                color: const Color(0xFFEAB308),
                title: 'Rate SisaRasa',
                onTap: () => showSnack(context, 'Thanks for your support! 💚'),
              ),
              SettingsTile(
                icon: Icons.info_outline,
                color: AppColors.textSecondary,
                title: 'About SisaRasa',
                onTap: () => context.push('/profile/about'),
              ),
            ]),
            const SizedBox(height: 24),

            // ---------- Privacy & data ----------
            SettingsGroup(title: 'Privacy & data', children: [
              SettingsTile(
                icon: Icons.privacy_tip_outlined,
                color: const Color(0xFF2563EB),
                title: 'Privacy policy',
                onTap: () => context.push('/legal/privacy'),
              ),
              SettingsTile(
                icon: Icons.download_outlined,
                color: const Color(0xFF0891B2),
                title: 'Export my data',
                subtitle: 'Copy a JSON file of your information',
                onTap: () => exportMyData(context, ref),
              ),
              SettingsTile(
                icon: Icons.delete_outline,
                color: AppColors.error,
                title: 'Delete account',
                subtitle: 'Permanently remove your account and data',
                onTap: () => showDeleteAccountFlow(context, ref),
              ),
            ]),
            const SizedBox(height: 24),

            // ---------- Log out ----------
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, ref),
                icon: const Icon(Icons.logout, size: 20),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  minimumSize: const Size.fromHeight(52),
                  side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  textStyle:
                      const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text('SisaRasa v1.0.0',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
          ]),
        ),
      ],
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log out?'),
        content: const Text("You'll need to sign in again to order food."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      signOutAndReset(ref);
      context.go('/login');
    }
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
            width: 44, height: 44, child: Icon(icon, size: 22, color: AppColors.text)),
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  final int meals;
  const _LevelChip({required this.meals});

  @override
  Widget build(BuildContext context) {
    final label = meals >= 15
        ? 'Planet Hero'
        : meals >= 5
            ? 'Food Hero'
            : meals >= 1
                ? 'Food Saver'
                : 'Newcomer';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Text('🌿 $label',
          style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
      decoration: cardDecoration(),
      child: Column(children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 4),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary)),
      ]),
    );
  }
}
