import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/store_actions.dart';
import '../../core/store_photo.dart';
import '../../core/utils.dart';
import '../../data/models.dart';
import '../../providers.dart';
import '../profile/profile_widgets.dart';
import 'review_sheet.dart';
import 'store_report_sheet.dart';

class StoreDetailScreen extends ConsumerStatefulWidget {
  final String storeId;
  const StoreDetailScreen({super.key, required this.storeId});

  @override
  ConsumerState<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends ConsumerState<StoreDetailScreen> {
  int selected = 0;
  int qty = 1;
  ReviewSort _reviewSort = ReviewSort.newest;

  @override
  Widget build(BuildContext context) {
    final store =
        ref.watch(storesProvider).firstWhere((s) => s.id == widget.storeId);
    final isFav = ref.watch(favoritesProvider).contains(store.id);
    // Toko baru milik penjual bisa saja belum punya paket, atau paket terpilih sudah dihapus.
    if (selected >= store.packages.length) selected = 0;
    final pkg = store.packages.isEmpty ? null : store.packages[selected];
    final maxQty = pkg == null ? 1 : pkg.stock.clamp(1, 5);
    final ownStore = store.isVendorStore; // pemilik tidak boleh memesan dari tokonya sendiri
    final ended = pkg != null && pkg.windowEnded(DateTime.now());

    return Scaffold(
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          height: 240,
          color: Color(store.color),
          child: Stack(children: [
            Positioned.fill(child: StorePhoto(store: store, emojiSize: 90)),
            SafeArea(
              child: Stack(children: [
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
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(store.name,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 6),
              const Tooltip(
                message: 'Verified by SisaRasa',
                child: Icon(Icons.verified, size: 22, color: AppColors.primary),
              ),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.star_rounded, color: AppColors.accent, size: 20),
              Text(' ${store.ratingLabel} (${store.reviewCount} reviews)  ·  ${store.distanceKm} km',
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
            const SizedBox(height: 12),
            StoreActions(store: store),
            if (store.hoursToday(DateTime.now()) != null) ...[
              const SizedBox(height: 6),
              Row(children: [
                const Icon(Icons.schedule, size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(store.hoursToday(DateTime.now())!,
                    style: const TextStyle(color: AppColors.textSecondary)),
              ]),
            ],
            if (ownStore) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This is how customers see your store. You cannot order from or review your own store.',
                      style: TextStyle(fontSize: 12.5, height: 1.4, color: Color(0xFF065F46)),
                    ),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 24),
            const Text('Choose a package',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (store.packages.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: cardDecoration(),
                child: const Text('No packages available right now. Check back soon!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            for (var i = 0; i < store.packages.length; i++)
              _packageTile(i, store.packages[i]),
            const SizedBox(height: 16),
            _reviewsSection(store),
          ]),
        ),
      ]),
      bottomNavigationBar: pkg == null
          ? null
          : SafeArea(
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
                onPressed: (pkg.stock == 0 || ended || ownStore)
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
                child: Text(ownStore
                    ? 'This is your store'
                    : ended
                        ? 'Pickup time ended'
                        : pkg.stock == 0
                            ? 'Sold out'
                            : 'Add to Cart  •  ${rupiah(pkg.promoPrice * qty)}'),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _writeReview(Store store) {
    if (store.isVendorStore) {
      showSnack(context, 'You cannot review your own store.');
      return;
    }
    final completed = ref
        .read(ordersProvider)
        .where((o) =>
            o.isMine && o.store.id == store.id && o.status == OrderStatus.completed)
        .toList();
    final pending = completed.where((o) => !o.reviewed).toList();

    if (kRequireCompletedOrder && pending.isEmpty) {
      showSnack(
        context,
        completed.isEmpty
            ? 'Complete an order from this store to leave a review.'
            : "You've already reviewed your orders from this store.",
      );
      return;
    }
    showReviewSheet(context,
        store: store, order: pending.isEmpty ? null : pending.first);
  }

  Future<void> _deleteReview(Store store, Review r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete review?'),
        content: const Text(
            'Your review will be removed and the store rating will be recalculated.'),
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
    if (ok != true || !mounted || r.id == null) return;
    ref.read(storesProvider.notifier).removeReview(store.id, r.id!);
    if (r.orderId != null) {
      ref.read(ordersProvider.notifier).setReviewed(r.orderId!, false);
    }
    showSnack(context, 'Review deleted');
  }

  Widget _reviewsSection(Store store) {
    final reviews = sortReviews(store.reviews, _reviewSort);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Expanded(
          child: Text('Reviews',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        TextButton.icon(
          onPressed: () => _writeReview(store),
          icon: const Icon(Icons.rate_review_outlined, size: 18),
          label: const Text('Write a review',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ),
      ]),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: cardDecoration(),
        child: Row(children: [
          Text(store.reviewCount == 0 ? '–' : store.rating.toStringAsFixed(1),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            StarRow(rating: store.rating, size: 22),
            const SizedBox(height: 4),
            Text('${store.reviewCount} reviews',
                style: const TextStyle(color: AppColors.textSecondary)),
          ]),
        ]),
      ),
      if (store.reviews.length > 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Wrap(spacing: 8, children: [
            for (final (sort, label) in const [
              (ReviewSort.newest, 'Newest'),
              (ReviewSort.highest, 'Highest'),
              (ReviewSort.lowest, 'Lowest'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _reviewSort == sort,
                showCheckmark: false,
                onSelected: (_) => setState(() => _reviewSort = sort),
                backgroundColor: Colors.white,
                selectedColor: AppColors.primaryTint,
                side: BorderSide(
                    color: _reviewSort == sort ? AppColors.primary : AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _reviewSort == sort ? AppColors.primary : AppColors.text,
                ),
              ),
          ]),
        ),
      if (reviews.isEmpty)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: const Text('No reviews yet. Be the first to share your experience!',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary)),
        )
      else
        for (final r in reviews)
          ReviewCard(
            review: r,
            onEdit: () => showReviewSheet(context, store: store, existing: r),
            onDelete: () => _deleteReview(store, r),
          ),
      const SizedBox(height: 8),
      Center(
        child: TextButton.icon(
          onPressed: () => showReportStoreSheet(context, store),
          icon: const Icon(Icons.flag_outlined, size: 18),
          label: const Text('Report this store'),
        ),
      ),
    ]);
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
          if (pkg.photo != null && isLocalPhotoPath(pkg.photo!))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(pkg.photo!),
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const SizedBox.shrink()),
              ),
            ),
          Row(children: [
            Expanded(
                child: Text(pkg.name,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
            Text(
                pkg.windowEnded(DateTime.now())
                    ? 'Pickup ended'
                    : pkg.stock == 0
                        ? 'Sold out'
                        : '${pkg.stock} left',
                style: TextStyle(
                    color: (pkg.stock == 0 || pkg.windowEnded(DateTime.now()))
                        ? AppColors.error
                        : AppColors.accent,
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
