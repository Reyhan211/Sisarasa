import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/geo.dart';

enum LocationStatus { idle, loading, ready, denied, deniedForever, serviceOff, error }

class UserLocation {
  final LocationStatus status;
  final double? lat;
  final double? lng;

  /// true kalau GPS berada jauh di luar area demo (mis. emulator di luar Surabaya).
  final bool outOfArea;

  const UserLocation({
    this.status = LocationStatus.idle,
    this.lat,
    this.lng,
    this.outOfArea = false,
  });

  bool get hasFix => status == LocationStatus.ready && lat != null && lng != null;
}

class LocationNotifier extends Notifier<UserLocation> {
  @override
  UserLocation build() => const UserLocation();

  Future<void> locate() async {
    state = const UserLocation(status: LocationStatus.loading);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        state = const UserLocation(status: LocationStatus.serviceOff);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        state = const UserLocation(status: LocationStatus.denied);
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        state = const UserLocation(status: LocationStatus.deniedForever);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      state = UserLocation(
        status: LocationStatus.ready,
        lat: pos.latitude,
        lng: pos.longitude,
        outOfArea: isOutsideServiceArea(pos.latitude, pos.longitude),
      );
    } catch (_) {
      state = const UserLocation(status: LocationStatus.error);
    }
  }

  /// Kembali memakai alamat tersimpan (tanpa GPS).
  void clear() => state = const UserLocation();
}

final locationProvider =
    NotifierProvider<LocationNotifier, UserLocation>(LocationNotifier.new);
