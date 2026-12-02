import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/store_photo.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../home/store_card.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  bool onlyAvailable = false;

  void _remove(Store s) {
    final notifier = ref.read(favoritesProvider.notifier);
    notifier.toggle(s.id);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(
      content: Text('${s.name} removed from favorites'),
      action: SnackBarAction(label: 'Undo', onPressed: () => notifier.toggle(s.id)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final favIds = ref.watch(favoritesProvider);
    final all = ref.watch(storesProvider);
    final favorites = all.where((s) => favIds.contains(s.id)).toList();
    final shown =
        onlyAvailable ? favorites.where((s) => s.totalStock > 0).toList() : favorites;

    final suggestions = all.where((s) => !favIds.contains(s.id)).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Favorites',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(
                '${favorites.length} saved ${favorites.length == 1 ? 'store' : 'stores'}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ]),
          ),
          if (favorites.isEmpty)
            _EmptyState(onExplore: () => context.go('/home'))
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: !onlyAvailable,
                  showCheckmark: false,
                  selectedColor: AppColors.primaryTint,
                  backgroundColor: Colors.white,
                  onSelected: (_) => setState(() => onlyAvailable = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Available now'),
                  selected: onlyAvailable,
                  showCheckmark: false,
                  selectedColor: AppColors.primaryTint,
                  backgroundColor: Colors.white,
                  onSelected: (_) => setState(() => onlyAvailable = true),
                ),
              ]),
            ),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text('No available favorites right now',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              )
            else
              for (final s in shown)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Dismissible(
                    key: ValueKey('fav-${s.id}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _remove(s),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.delete_outline, color: Colors.white),
                    ),
                    child: _FavoriteTile(store: s, onRemove: () => _remove(s)),
                  ),
                ),
          ],
          if (suggestions.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text('You might also like',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            ),
            SizedBox(
              height: 224,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: suggestions.length > 5 ? 5 : suggestions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) =>
                    StoreCard(store: suggestions[i], compact: true),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Kartu favorit horizontal yang ringkas: thumbnail di kiri, info di kanan.
class _FavoriteTile extends StatelessWidget {
  final Store store;
  final VoidCallback onRemove;
  const _FavoriteTile({required this.store, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final pkg = store.bestPackage;
    final soldOut = store.totalStock == 0;

    return GestureDetector(
      onTap: () => context.push('/store/${store.id}'),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: cardDecoration(),
        child: Row(children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
                color: Color(store.color),
                borderRadius: BorderRadius.circular(14)),
            child: Stack(children: [
              Positioned.fill(
                child: StorePhoto(
                  store: store,
                  emojiSize: 42,
                  radius: BorderRadius.circular(14),
                ),
              ),
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: soldOut ? AppColors.textSecondary : AppColors.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    soldOut ? 'Sold out' : '${store.totalStock} left',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(store.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                ),
                InkWell(
                  onTap: onRemove,
                  customBorder: const CircleBorder(),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.favorite, size: 22, color: AppColors.error),
                  ),
                ),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                Text(' ${store.ratingLabel} (${store.reviewCount})  ·  ${store.distanceKm} km',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                const Icon(Icons.schedule,
                    size: 14, color: AppColors.textSecondary),
                Text(' Pickup ${pkg.pickupLabel}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ]),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(rupiah(pkg.promoPrice),
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                  Text(rupiah(pkg.normalPrice),
                      style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: AppColors.textSecondary,
                          fontSize: 12)),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFEDD5),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text('-${pkg.discountPercent}%',
                        style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onExplore;
  const _EmptyState({required this.onExplore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(children: [
        Container(
          width: 96,
          height: 96,
          decoration: const BoxDecoration(
              color: AppColors.primaryTint, shape: BoxShape.circle),
          child: const Icon(Icons.favorite_border,
              size: 44, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        const Text('No favorites yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Tap the heart on a store to save it here',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 20),
        SizedBox(
          width: 200,
          child: ElevatedButton(
              onPressed: onExplore, child: const Text('Explore stores')),
        ),
      ]),
    );
  }
}
