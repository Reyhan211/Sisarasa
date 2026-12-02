import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme.dart';
import '../../core/store_photo.dart';
import '../location/location_sheet.dart';
import '../location/location_state.dart';
import '../../core/utils.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../providers.dart';

/// Peta layar penuh: marker toko, chip kategori melayang, dan kartu info saat marker diketuk.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static final _center = LatLng(-7.2650, 112.7520);
  static const _zoom = 13.5;

  final _controller = MapController();
  String category = 'All';
  String? selectedId;

  void _select(Store s) {
    setState(() => selectedId = s.id);
    _controller.move(LatLng(s.lat, s.lng), _controller.camera.zoom);
  }

  Marker _marker(Store s, bool isSelected) {
    final size = isSelected ? 58.0 : 44.0;
    return Marker(
      point: LatLng(s.lat, s.lng),
      width: size,
      height: size,
      child: GestureDetector(
        onTap: () => _select(s),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: AppColors.primary,
            shape: BoxShape.circle,
            border: Border.all(
                color: isSelected ? AppColors.accent : Colors.white,
                width: isSelected ? 3 : 2),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2)),
            ],
          ),
          child: Center(
              child: Text(s.emoji,
                  style: TextStyle(fontSize: isSelected ? 28 : 20))),
        ),
      ),
    );
  }

  Future<void> _locateMe() async {
    await ref.read(locationProvider.notifier).locate();
    if (!mounted) return;
    final loc = ref.read(locationProvider);
    if (loc.hasFix && !loc.outOfArea) {
      _controller.move(LatLng(loc.lat!, loc.lng!), 15);
    } else {
      _controller.move(_center, _zoom);
    }
    reportLocationResult(context, loc);
  }

  @override
  Widget build(BuildContext context) {
    final loc = ref.watch(locationProvider);
    final userPoint = loc.hasFix && !loc.outOfArea ? LatLng(loc.lat!, loc.lng!) : null;
    final allStores = ref.watch(visibleStoresProvider);
    final stores = category == 'All'
        ? allStores
        : allStores.where((s) => s.category == category).toList();

    Store? selected;
    for (final s in stores) {
      if (s.id == selectedId) selected = s;
    }

    // Marker terpilih digambar paling akhir supaya ada di atas.
    final ordered = [
      ...stores.where((s) => s.id != selected?.id),
      if (selected != null) selected,
    ];

    final chips = [const StoreCategory('All', '🗺️'), ...storeCategories];
    final top = MediaQuery.of(context).padding.top;

    return Stack(children: [
      Positioned.fill(
        child: FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: _zoom,
            minZoom: 10,
            maxZoom: 18,
            onTap: (_, __) => setState(() => selectedId = null),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.sisarasa',
            ),
            MarkerLayer(
              markers: [
                for (final s in ordered) _marker(s, s.id == selected?.id),
                if (userPoint != null)
                  Marker(
                    point: userPoint,
                    width: 24,
                    height: 24,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
            RichAttributionWidget(
              attributions: [TextSourceAttribution('OpenStreetMap contributors')],
            ),
          ],
        ),
      ),

      // Chip kategori melayang di atas peta
      Positioned(
        top: top + 12,
        left: 0,
        right: 0,
        child: SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: chips.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final c = chips[i];
              final active = category == c.name;
              return GestureDetector(
                onTap: () => setState(() {
                  category = c.name;
                  selectedId = null;
                }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 6,
                          offset: Offset(0, 2)),
                    ],
                  ),
                  child: Center(
                    child: Text('${c.emoji} ${c.name}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : AppColors.text)),
                  ),
                ),
              );
            },
          ),
        ),
      ),

      // Tombol kembali ke pusat peta
      Positioned(
        top: top + 64,
        right: 16,
        child: Material(
          color: Colors.white,
          elevation: 3,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: _locateMe,
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),
        ),
      ),

      // Kartu info toko yang dipilih
      Positioned(
        left: 16,
        right: 16,
        bottom: 16,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween<Offset>(
                      begin: const Offset(0, 0.15), end: Offset.zero)
                  .animate(anim),
              child: child,
            ),
          ),
          child: selected == null
              ? const SizedBox.shrink(key: ValueKey('none'))
              : _StoreInfoCard(key: ValueKey(selected.id), store: selected),
        ),
      ),
    ]);
  }
}

class _StoreInfoCard extends ConsumerWidget {
  final Store store;
  const _StoreInfoCard({super.key, required this.store});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoritesProvider).contains(store.id);
    final pkg = store.bestPackage;
    final soldOut = store.totalStock == 0;

    return Material(
      color: Colors.white,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                  color: Color(store.color),
                  borderRadius: BorderRadius.circular(12)),
              child: StorePhoto(
                store: store,
                emojiSize: 28,
                radius: BorderRadius.circular(12),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(store.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Row(children: [
                  const Icon(Icons.star_rounded,
                      size: 16, color: AppColors.accent),
                  Text(' ${store.ratingLabel} (${store.reviewCount})  ·  ${store.distanceKm} km',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                ]),
                const SizedBox(height: 2),
                Text('Pickup ${pkg.pickupLabel}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ]),
            ),
            InkWell(
              onTap: () => ref.read(favoritesProvider.notifier).toggle(store.id),
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? AppColors.error : AppColors.textSecondary),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Badge(
              label: soldOut ? 'Sold out' : '${pkg.discountPercent}% OFF',
              color: soldOut ? AppColors.textSecondary : AppColors.primary,
            ),
            if (!soldOut) ...[
              const SizedBox(width: 8),
              _Badge(label: '${store.totalStock} left', color: AppColors.accent),
            ],
            const Spacer(),
            Text(rupiah(pkg.promoPrice),
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary)),
          ]),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => context.push('/store/${store.id}'),
            child: const Text('View Deals'),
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
