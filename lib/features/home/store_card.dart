import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/store_photo.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';

class StoreCard extends ConsumerWidget {
  final Store store;

  /// compact = true untuk kartu kecil di daftar horizontal (Home).
  final bool compact;
  const StoreCard({super.key, required this.store, this.compact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoritesProvider).contains(store.id);
    final pkg = store.bestPackage;
    final soldOut = store.totalStock == 0;

    return GestureDetector(
      onTap: () => context.push('/store/${store.id}'),
      child: Container(
        width: compact ? 260 : null,
        margin: EdgeInsets.only(bottom: compact ? 0 : 16),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Foto: taruh file di assets/images/stores/<id>.jpg (lihat README di folder itu)
          Container(
            height: compact ? 110 : 140,
            decoration: BoxDecoration(
              color: Color(store.color),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Stack(children: [
              Positioned.fill(
                child: StorePhoto(
                  store: store,
                  emojiSize: compact ? 48 : 64,
                  radius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
              ),
              Positioned(
                top: 10,
                left: 10,
                child: _Badge(
                  label: soldOut ? 'Sold out' : '${pkg.discountPercent}% OFF',
                  color: soldOut ? AppColors.textSecondary : AppColors.primary,
                ),
              ),
              if (!soldOut)
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: _Badge(
                      label: '${store.totalStock} left', color: AppColors.accent),
                ),
              Positioned(
                top: 6,
                right: 6,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.white,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () =>
                        ref.read(favoritesProvider.notifier).toggle(store.id),
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                        size: 20,
                        color: isFav ? AppColors.error : AppColors.textSecondary),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 12 : 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.star_rounded, size: 18, color: AppColors.accent),
                Text(' ${store.ratingLabel} (${store.reviewCount})  ·  ${store.distanceKm} km',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ]),
              if (!compact) ...[
                const SizedBox(height: 4),
                Text('Pickup ${pkg.pickupLabel}',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ],
              SizedBox(height: compact ? 8 : 10),
              Row(children: [
                Text(rupiah(pkg.normalPrice),
                    style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.textSecondary)),
                const SizedBox(width: 8),
                Text(rupiah(pkg.promoPrice),
                    style: TextStyle(
                        color: AppColors.primary,
                        fontSize: compact ? 16 : 18,
                        fontWeight: FontWeight.w800)),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
