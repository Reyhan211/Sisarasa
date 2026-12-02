import 'dart:math' as math;

/// Pusat area layanan demo (Surabaya, Gubeng) dan radius yang dianggap "dalam area".
const serviceCenterLat = -7.2675;
const serviceCenterLng = 112.7520;
const serviceRadiusKm = 50.0;

/// Jarak dua titik (km) dengan rumus haversine.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

bool isOutsideServiceArea(double lat, double lng) =>
    distanceKm(lat, lng, serviceCenterLat, serviceCenterLng) > serviceRadiusKm;
