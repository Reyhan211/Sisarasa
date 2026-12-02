import 'package:shared_preferences/shared_preferences.dart';

const _onboardedKey = 'onboarded';

/// Apakah pengguna sudah melihat layar pengantar (onboarding).
Future<bool> hasSeenOnboarding() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardedKey) ?? false;
  } catch (_) {
    return false;
  }
}

Future<void> markOnboardingSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardedKey, true);
  } catch (_) {
    // Kalau gagal menyimpan, onboarding akan tampil lagi saat dibuka ulang; tidak fatal.
  }
}
