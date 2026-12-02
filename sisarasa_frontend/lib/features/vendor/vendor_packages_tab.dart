import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../../core/store_photo.dart' show isLocalPhotoPath;
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

class VendorPackagesTab extends ConsumerWidget {
  const VendorPackagesTab({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, FoodPackage p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete package?'),
        content: Text('"${p.name}" will no longer be available to customers.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    ref.read(storesProvider.notifier).deletePackage(vendorStoreId, p.id);
    showSnack(context, 'Package deleted');
  }

  void _duplicate(BuildContext context, WidgetRef ref, FoodPackage p) {
    final copy = FoodPackage(
      id: 'vp${DateTime.now().microsecondsSinceEpoch}',
      name: '${p.name} (copy)',
      contents: p.contents,
      normalPrice: p.normalPrice,
      promoPrice: p.promoPrice,
      stock: p.baseStock,
      pickupStart: p.pickupStart,
      pickupEnd: p.pickupEnd,
      daily: p.daily,
      photo: p.photo,
      enforceWindow: true,
    );
    ref.read(storesProvider.notifier).addPackage(vendorStoreId, copy);
    context.push('/vendor/package/${copy.id}');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final store = ref.watch(vendorStoreProvider);
    if (store == null) return const SizedBox.shrink();
    final stores = ref.read(storesProvider.notifier);

    return ListView(padding: const EdgeInsets.all(20), children: [
      ElevatedButton.icon(
        onPressed: () => context.push('/vendor/package'),
        icon: const Icon(Icons.add),
        label: const Text('Add package'),
      ),
      const SizedBox(height: 16),
      if (store.packages.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 48),
          child: Column(children: [
            Icon(Icons.inventory_2_outlined, size: 56, color: AppColors.textSecondary),
            SizedBox(height: 12),
            Text('No packages yet',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('Bundle your surplus food into a discounted package.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary)),
          ]),
        ),
      for (final p in store.packages)
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 12),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (p.photo != null && isLocalPhotoPath(p.photo!))
                Padding(
                  padding: const EdgeInsets.only(right: 12, top: 2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(File(p.photo!),
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox(width: 56, height: 56)),
                  ),
                ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text(p.contents,
                      style: const TextStyle(
                          fontSize: 13, color: AppColors.textSecondary)),
                ]),
              ),
              PopupMenuButton<String>(
                tooltip: 'Package options',
                icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                onSelected: (v) {
                  if (v == 'edit') context.push('/vendor/package/${p.id}');
                  if (v == 'duplicate') _duplicate(context, ref, p);
                  if (v == 'delete') _delete(context, ref, p);
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                  PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: AppColors.error))),
                ],
              ),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Text(rupiah(p.promoPrice),
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary)),
              const SizedBox(width: 8),
              Text(rupiah(p.normalPrice),
                  style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.lineThrough)),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text('-${p.discountPercent}%',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
              ),
            ]),
            const SizedBox(height: 8),
            if (p.daily || p.windowEnded(now))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Wrap(spacing: 6, children: [
                  if (p.daily)
                    const _Tag('Repeats daily', AppColors.primary),
                  if (p.windowEnded(now))
                    const _Tag('Pickup time ended', AppColors.error),
                ]),
              ),
            Row(children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              Text('Pickup ${p.pickupLabel}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const Spacer(),
              if (p.stock == 0)
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Text('Sold out',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: AppColors.error)),
                )
              else ...[
                IconButton(
                  tooltip: 'Decrease stock',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => stores.setStock(p.id, p.stock - 1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('${p.stock} left',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                IconButton(
                  tooltip: 'Increase stock',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => stores.setStock(p.id, p.stock + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
              if (p.stock == 0)
                TextButton(
                  onPressed: () => stores.setStock(p.id, 1),
                  child: const Text('Restock'),
                ),
            ]),
          ]),
        ),
      if (store.packages.any((p) => p.daily)) ...[
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            stores.startNewDay();
            showSnack(context, 'New day: daily packages are restocked.');
          },
          icon: const Icon(Icons.wb_sunny_outlined),
          label: const Text('Demo: simulate a new day'),
        ),
      ],
    ]);
  }
}

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag(this.text, this.color);

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text,
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color)),
      );
}
