import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';

class StoreCard extends ConsumerWidget {
  final Store store;
  const StoreCard({super.key, required this.store});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoritesProvider).contains(store.id);
    final pkg = store.packages.first;
    final soldOut = store.totalStock == 0;

    return GestureDetector(
      onTap: () => context.push('/store/${store.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // TODO: ganti dengan Image.network(foto toko) saat API siap
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: Color(store.color),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Stack(children: [
              Center(
                  child: Text(store.emoji, style: const TextStyle(fontSize: 64))),
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: soldOut ? AppColors.textSecondary : AppColors.accent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    soldOut ? 'Habis' : 'Sisa ${store.totalStock} porsi',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700),
                  ),
                ),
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
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(store.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.star_rounded, size: 18, color: AppColors.accent),
                Text(' ${store.rating} (${store.reviewCount})  ·  ${store.distanceKm} km',
                    style: const TextStyle(color: AppColors.textSecondary)),
              ]),
              const SizedBox(height: 4),
              Text('Ambil ${pkg.pickupLabel}',
                  style: const TextStyle(color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              Row(children: [
                Text(rupiah(pkg.normalPrice),
                    style: const TextStyle(
                        decoration: TextDecoration.lineThrough,
                        color: AppColors.textSecondary)),
                const SizedBox(width: 8),
                Text(rupiah(pkg.promoPrice),
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 18,
                        fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFEDD5),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text('-${pkg.discountPercent}%',
                      style: const TextStyle(
                          color: AppColors.accent, fontWeight: FontWeight.w800)),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
