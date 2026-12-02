import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/store_photo.dart';
import '../../core/theme.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import 'photo_field.dart';
import 'vendor_state.dart';

class VendorStoreTab extends ConsumerWidget {
  const VendorStoreTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(vendorStoreProvider);
    final profile = ref.watch(vendorProvider).profile;
    if (store == null) return const SizedBox.shrink();

    return ListView(padding: const EdgeInsets.all(20), children: [
      Container(
        decoration: cardDecoration(),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(height: 140, child: StorePhoto(store: store, emojiSize: 64)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(store.name,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.verified, size: 20, color: AppColors.primary),
                const SizedBox(width: 2),
                const Text('Verified',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary)),
              ]),
              const SizedBox(height: 2),
              Text('${store.category} · ${store.address}',
                  style: const TextStyle(color: AppColors.textSecondary)),
              if (profile != null && profile.description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(profile.description, style: const TextStyle(height: 1.4)),
              ],
              if (store.diets.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final d in (store.diets.toList()..sort()))
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(d,
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                    ),
                ]),
              ],
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 20),
      SettingsGroup(children: [
        SwitchSettingTile(
          icon: Icons.storefront_outlined,
          title: 'Accepting orders',
          subtitle: store.open
              ? 'Customers can see and order from your store'
              : 'Your store is hidden from customers',
          value: store.open,
          onChanged: (v) => ref.read(storesProvider.notifier).setOpen(store.id, v),
        ),
        SettingsTile(
          icon: Icons.edit_outlined,
          color: const Color(0xFF2563EB),
          title: 'Edit store info',
          onTap: () => context.push('/vendor/edit'),
        ),
        SettingsTile(
          icon: Icons.visibility_outlined,
          color: const Color(0xFF7C3AED),
          title: 'View as customer',
          subtitle: 'See how your store looks in the app',
          onTap: () => context.push('/store/${store.id}'),
        ),
      ]),
      const SizedBox(height: 20),
      SettingsGroup(title: 'Store page', children: [
        SettingsTile(
          icon: Icons.photo_camera_outlined,
          color: AppColors.accent,
          title: 'Store photo',
          subtitle: 'Shown to customers on your store page',
          onTap: () async {
            final path = await pickPhotoPath(context, allowGallery: true);
            if (path != null && context.mounted) {
              ref.read(storesProvider.notifier).setPhoto(store.id, path);
              showSnack(context, 'Store photo updated');
            }
          },
        ),
        SettingsTile(
          icon: Icons.location_on_outlined,
          color: const Color(0xFF2563EB),
          title: 'Pin location on map',
          subtitle:
              '${store.lat.toStringAsFixed(4)}, ${store.lng.toStringAsFixed(4)}',
          onTap: () => context.push('/vendor/location'),
        ),
        SettingsTile(
          icon: Icons.schedule,
          color: const Color(0xFF0891B2),
          title: 'Opening hours',
          subtitle: store.hoursToday(DateTime.now()) ?? 'Not set yet',
          onTap: () => context.push('/vendor/hours'),
        ),
        SettingsTile(
          icon: Icons.star_outline_rounded,
          color: const Color(0xFFEAB308),
          title: 'Reviews',
          value: store.reviewCount == 0 ? 'None yet' : '${store.reviewCount}',
          onTap: () => context.push('/vendor/reviews'),
        ),
        SettingsTile(
          icon: Icons.help_outline,
          color: const Color(0xFF2563EB),
          title: 'Vendor help',
          subtitle: 'Fees, payouts and policies',
          onTap: () => context.push('/vendor/help'),
        ),
      ]),
      const SizedBox(height: 20),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => context.go('/profile'),
        icon: const Icon(Icons.swap_horiz),
        label: const Text('Back to customer mode'),
      ),
    ]);
  }
}
