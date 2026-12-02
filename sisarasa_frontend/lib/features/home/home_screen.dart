import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../data/sections.dart';
import '../../data/store_filter.dart';
import 'filter_sheet.dart';
import '../../providers.dart';
import '../location/location_sheet.dart';
import '../location/location_state.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_state.dart';
import 'store_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stores = ref.watch(filteredStoresProvider);
    final allStores = ref.watch(storesProvider);
    final filter = ref.watch(filterProvider);
    final cartCount = ref.watch(cartCountProvider);
    final settings = ref.watch(settingsProvider);
    final loc = ref.watch(locationProvider);
    final usingGps = loc.hasFix && !loc.outOfArea;
    final query = ref.watch(searchQueryProvider);
    final resultsMode = filter.isActive || query.isNotEmpty;
    final showList = resultsMode || stores.isEmpty;
    final maxDiscount = allStores.isEmpty
        ? 0
        : allStores.map((s) => s.maxDiscount).reduce((a, b) => a > b ? a : b);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          // Header: lokasi + notifikasi
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => showLocationSheet(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Location',
                          style: TextStyle(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 2),
                      Row(children: [
                        Icon(usingGps ? Icons.my_location : Icons.location_on,
                            color: AppColors.primary, size: 20),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            usingGps
                                ? 'Current location'
                                : (settings.defaultAddress?.detail ?? 'Set your location'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, size: 20),
                      ]),
                    ]),
                  ),
                ),
              ),
              const NotificationBell(),
              const SizedBox(width: 8),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                child: Stack(alignment: Alignment.center, children: [
                  IconButton(
                      onPressed: () => context.push('/cart'),
                      icon: const Icon(Icons.shopping_cart_outlined)),
                  if (cartCount > 0)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 18, minHeight: 18),
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                            color: AppColors.accent,
                            borderRadius: BorderRadius.circular(9)),
                        child: Center(
                          child: Text('$cartCount',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800)),
                        ),
                      ),
                    ),
                ]),
              ),
            ]),
          ),

          // Search + filter
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Row(children: [
              Expanded(
                child: TextField(
                  onChanged: (v) =>
                      ref.read(searchQueryProvider.notifier).state = v,
                  decoration: const InputDecoration(
                    hintText: 'Search stores or food',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Stack(clipBehavior: Clip.none, children: [
                Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => showFilterSheet(context),
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.tune, color: Colors.white),
                    ),
                  ),
                ),
                if (filter.activeCount > 0)
                  Positioned(
                    top: -6,
                    right: -6,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                          color: AppColors.accent, shape: BoxShape.circle),
                      child: Center(
                        child: Text('${filter.activeCount}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ),
              ]),
            ]),
          ),

          if (settings.diets.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => context.push('/profile/preferences'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    const Icon(Icons.restaurant_menu,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${(settings.diets.toList()..sort()).join(', ')} · within ${settings.radiusKm.round()} km',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF065F46)),
                      ),
                    ),
                    const Text('Edit',
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                  ]),
                ),
              ),
            ),

          if (showList) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
              child: Row(children: [
                Text('${stores.length} results',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const Spacer(),
                if (filter.isActive)
                  TextButton(
                    style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary),
                    onPressed: () => ref.read(filterProvider.notifier).state =
                        const StoreFilter(),
                    child: const Text('Clear filters'),
                  ),
              ]),
            ),
            if (stores.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
                child: Column(children: [
                  const Icon(Icons.search_off,
                      size: 48, color: AppColors.textSecondary),
                  const SizedBox(height: 12),
                  const Text('No stores found',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(
                    'Try a bigger search radius (now ${settings.radiusKm.round()} km) or fewer dietary filters.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                  TextButton(
                    onPressed: () => context.push('/profile/preferences'),
                    child: const Text('Edit food preferences'),
                  ),
                ]),
              )
            else
              for (final s in stores)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: StoreCard(store: s),
                ),
          ] else ...[
          // Promo banner
          _PromoBanner(maxDiscount: maxDiscount),

          // Category
          _SectionHeader(
            title: 'Category',
            action: 'See All',
            onTap: () => context.push('/categories'),
          ),
          SizedBox(
            height: 100,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: math.min(5, storeCategories.length),
              separatorBuilder: (_, __) => const SizedBox(width: 16),
              itemBuilder: (_, i) {
                final c = storeCategories[i];
                return GestureDetector(
                  onTap: () =>
                      context.push('/category/${Uri.encodeComponent(c.name)}'),
                  child: SizedBox(
                    width: 72,
                    child: Column(children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: AppColors.primaryTint,
                        child: Text(c.emoji, style: const TextStyle(fontSize: 30)),
                      ),
                      const SizedBox(height: 8),
                      Text(c.name,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                );
              },
            ),
          ),

          // Sections (swipe ke samping)
          for (final section in StoreSection.values)
            _SectionBlock(section: section, stores: stores),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onTap;
  const _SectionHeader(
      {required this.title, required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
      child: Row(children: [
        Text(title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const Spacer(),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
          onPressed: onTap,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(action, style: const TextStyle(fontWeight: FontWeight.w700)),
            const Icon(Icons.chevron_right, size: 20),
          ]),
        ),
      ]),
    );
  }
}

/// Satu section: judul + "More" + toko yang bisa digeser ke samping.
class _SectionBlock extends StatelessWidget {
  final StoreSection section;
  final List<Store> stores;
  const _SectionBlock({required this.section, required this.stores});

  @override
  Widget build(BuildContext context) {
    final items = section.apply(stores).take(5).toList();
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _SectionHeader(
        title: section.title,
        action: 'More',
        onTap: () => context.push('/section/${section.name}'),
      ),
      SizedBox(
        height: 224,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) => StoreCard(store: items[i], compact: true),
        ),
      ),
    ]);
  }
}

class _BannerData {
  final String title;
  final String subtitle;
  final String button;
  final String emoji;
  final Color background;
  final Color titleColor;
  final String route;
  const _BannerData(this.title, this.subtitle, this.button, this.emoji,
      this.background, this.titleColor, this.route);
}

class _PromoBanner extends StatefulWidget {
  final int maxDiscount;
  const _PromoBanner({required this.maxDiscount});

  @override
  State<_PromoBanner> createState() => _PromoBannerState();
}

class _PromoBannerState extends State<_PromoBanner> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banners = [
      _BannerData(
        'Up to ${widget.maxDiscount}% off!',
        'Rescued food at big discounts every day',
        'Shop Now',
        '🥖',
        AppColors.primaryTint,
        AppColors.primary,
        '/section/bestDeals',
      ),
      const _BannerData(
        'Last call!',
        'Grab it before the pickup time runs out',
        'Order Now',
        '⏰',
        Color(0xFFFFEDD5),
        Color(0xFFC2410C),
        '/section/endingSoon',
      ),
      const _BannerData(
        'Fresh & nearby',
        'Find surplus food deals close to you',
        'Explore',
        '📍',
        Color(0xFFE0F2FE),
        Color(0xFF0369A1),
        '/section/nearby',
      ),
    ];

    return Column(children: [
      SizedBox(
        height: 176,
        child: PageView.builder(
          controller: _controller,
          itemCount: banners.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) {
            final b = banners[i];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: b.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(b.title,
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: b.titleColor)),
                        const SizedBox(height: 6),
                        Text(b.subtitle,
                            maxLines: 2,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            textStyle: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () => context.push(b.route),
                          child: Text(b.button),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(b.emoji, style: const TextStyle(fontSize: 72)),
                ]),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < banners.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == _page ? 18 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == _page ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ]),
    ]);
  }
}
