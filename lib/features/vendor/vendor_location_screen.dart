import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/geo.dart';
import '../../core/theme.dart';
import '../../providers.dart';
import '../location/location_sheet.dart';
import '../location/location_state.dart';
import '../profile/profile_widgets.dart';
import 'vendor_state.dart';

/// Penjual menandai lokasi toko di peta (ketuk untuk memindahkan pin).
class VendorLocationScreen extends ConsumerStatefulWidget {
  const VendorLocationScreen({super.key});

  @override
  ConsumerState<VendorLocationScreen> createState() => _VendorLocationScreenState();
}

class _VendorLocationScreenState extends ConsumerState<VendorLocationScreen> {
  final _controller = MapController();
  late LatLng _picked;

  @override
  void initState() {
    super.initState();
    final store = ref.read(vendorStoreProvider);
    _picked = store == null
        ? const LatLng(serviceCenterLat, serviceCenterLng)
        : LatLng(store.lat, store.lng);
  }

  Future<void> _useMyLocation() async {
    await ref.read(locationProvider.notifier).locate();
    if (!mounted) return;
    final loc = ref.read(locationProvider);
    if (loc.hasFix) {
      final point = LatLng(loc.lat!, loc.lng!);
      setState(() => _picked = point);
      _controller.move(point, 17);
    }
    reportLocationResult(context, loc);
  }

  void _confirm() {
    ref
        .read(storesProvider.notifier)
        .setLocation(vendorStoreId, _picked.latitude, _picked.longitude);
    context.pop();
    showSnack(context, 'Store location saved');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pin your store')),
      body: Stack(children: [
        FlutterMap(
          mapController: _controller,
          options: MapOptions(
            initialCenter: _picked,
            initialZoom: 16,
            minZoom: 10,
            maxZoom: 18,
            onTap: (_, point) => setState(() => _picked = point),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.sisarasa',
            ),
            MarkerLayer(markers: [
              Marker(
                point: _picked,
                width: 48,
                height: 48,
                alignment: Alignment.topCenter,
                child: const Icon(Icons.location_on, size: 48, color: AppColors.error),
              ),
            ]),
          ],
        ),
        Positioned(
          left: 16,
          right: 16,
          top: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: const Text('Tap the map to place the pin exactly at your store entrance.',
                style: TextStyle(fontSize: 13)),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(
                '${_picked.latitude.toStringAsFixed(5)}, ${_picked.longitude.toStringAsFixed(5)}',
                style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 10),
            Row(children: [
              OutlinedButton.icon(
                onPressed: _useMyLocation,
                icon: const Icon(Icons.my_location, size: 18),
                label: const Text('Use GPS'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                    onPressed: _confirm, child: const Text('Confirm location')),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
