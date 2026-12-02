import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';

class StoreDetailScreen extends ConsumerStatefulWidget {
  final String storeId;
  const StoreDetailScreen({super.key, required this.storeId});

  @override
  ConsumerState<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends ConsumerState<StoreDetailScreen> {
  int selected = 0;
  int qty = 1;

  @override
  Widget build(BuildContext context) {
    final store =
        ref.watch(storesProvider).firstWhere((s) => s.id == widget.storeId);
    final isFav = ref.watch(favoritesProvider).contains(store.id);
    final pkg = store.packages[selected];
    final maxQty = pkg.stock.clamp(1, 5);

    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          height: 240,
          color: Color(store.color),
          child: SafeArea(
            child: Stack(children: [
              Center(child: Text(store.emoji, style: const TextStyle(fontSize: 90))),
              Positioned(
                top: 8,
                left: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back)),
                ),
              ),
              Positioned(
                top: 8,
                right: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    onPressed: () =>
                        ref.read(favoritesProvider.notifier).toggle(store.id),
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                        color: isFav ? AppColors.error : AppColors.text),
                  ),
                ),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(store.name,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.star_rounded, color: AppColors.accent, size: 20),
              Text(' ${store.rating} (${store.reviewCount} reviews)  ·  ${store.distanceKm} km',
                  style: const TextStyle(color: AppColors.textSecondary)),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.place_outlined, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Expanded(
                  child: Text(store.address,
                      style: const TextStyle(color: AppColors.textSecondary))),
            ]),
            const SizedBox(height: 24),
            const Text('Choose a package',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (var i = 0; i < store.packages.length; i++)
              _packageTile(i, store.packages[i]),
            const SizedBox(height: 16),
            const Text('Reviews',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final r in store.reviews)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration(),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(r.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const Spacer(),
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.accent),
                    Text(' ${r.rating}'),
                  ]),
                  const SizedBox(height: 4),
                  Text(r.comment,
                      style: const TextStyle(color: AppColors.textSecondary)),
                ]),
              ),
          ]),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border))),
          child: Row(children: [
            IconButton(
                onPressed: qty > 1 ? () => setState(() => qty--) : null,
                icon: const Icon(Icons.remove_circle_outline)),
            Text('$qty', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            IconButton(
                onPressed: qty < maxQty ? () => setState(() => qty++) : null,
                icon: const Icon(Icons.add_circle_outline)),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: pkg.stock == 0
                    ? null
                    : () {
                        ref.read(cartProvider.notifier).add(store, pkg, qty);
                        final messenger = ScaffoldMessenger.of(context);
                        messenger.hideCurrentSnackBar();
                        messenger.showSnackBar(SnackBar(
                          content: Text('${pkg.name} added to cart'),
                          action: SnackBarAction(
                            label: 'View cart',
                            onPressed: () => context.push('/cart'),
                          ),
                        ));
                      },
                child: Text(pkg.stock == 0
                    ? 'Sold out'
                    : 'Add to Cart  •  ${rupiah(pkg.promoPrice * qty)}'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _packageTile(int i, FoodPackage pkg) {
    final active = selected == i;
    return GestureDetector(
      onTap: () => setState(() {
        selected = i;
        qty = 1;
      }),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryTint : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: active ? AppColors.primary : AppColors.border,
              width: active ? 1.5 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(pkg.name,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
            Text(pkg.stock == 0 ? 'Sold out' : '${pkg.stock} left',
                style: TextStyle(
                    color: pkg.stock == 0 ? AppColors.error : AppColors.accent,
                    fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          Text(pkg.contents, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text('Pickup ${pkg.pickupLabel}',
              style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(children: [
            Text(rupiah(pkg.normalPrice),
                style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: AppColors.textSecondary)),
            const SizedBox(width: 8),
            Text(rupiah(pkg.promoPrice),
                style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17)),
          ]),
        ]),
      ),
    );
  }
}
