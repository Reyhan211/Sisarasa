import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../core/theme.dart';
import '../../data/models.dart';

class StoreMap extends StatelessWidget {
  final List<Store> stores;
  const StoreMap({super.key, required this.stores});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(-7.2650, 112.7520),
          initialZoom: 13.5,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.sisarasa',
          ),
          MarkerLayer(
            markers: stores
                .map((s) => Marker(
                      point: LatLng(s.lat, s.lng),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () => context.push('/store/${s.id}'),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Center(
                              child: Text(s.emoji,
                                  style: const TextStyle(fontSize: 20))),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
