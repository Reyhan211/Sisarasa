import 'package:url_launcher/url_launcher.dart';

/// Mengubah nomor lokal (08xx...) menjadi format internasional tanpa plus (628xx...)
/// untuk tautan WhatsApp. Nomor yang sudah berawalan 62 atau +62 dibiarkan.
String toIntlPhone(String raw) {
  var s = raw.replaceAll(RegExp(r'[^0-9+]'), '');
  if (s.startsWith('+')) s = s.substring(1);
  if (s.startsWith('0')) s = '62${s.substring(1)}';
  return s;
}

Uri directionsUri(double lat, double lng) => Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving');

Uri whatsappUri(String phone, {String? text}) {
  final base = 'https://wa.me/${toIntlPhone(phone)}';
  return Uri.parse(text == null ? base : '$base?text=${Uri.encodeComponent(text)}');
}

Uri telUri(String phone) => Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));

Future<bool> _open(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

Future<bool> openDirections(double lat, double lng) => _open(directionsUri(lat, lng));
Future<bool> callPhone(String phone) => _open(telUri(phone));
Future<bool> openWhatsApp(String phone, {String? text}) =>
    _open(whatsappUri(phone, text: text));
