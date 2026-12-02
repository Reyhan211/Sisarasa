/// Validasi data verifikasi penjual (format Indonesia).
/// Ini pemeriksaan awal di aplikasi; verifikasi keaslian dokumen tetap dilakukan tim/back-end.

const _provinceCodes = {
  11, 12, 13, 14, 15, 16, 17, 18, 19, 21, //
  31, 32, 33, 34, 35, 36, 51, 52, 53, //
  61, 62, 63, 64, 65, 71, 72, 73, 74, 75, 76, //
  81, 82, 91, 92, 93, 94, 95, 96,
};

String digitsOnly(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

/// Contoh NIK yang valid untuk uji coba (BUKAN data orang sungguhan).
const sampleNik = '3578010101900001';

/// Mengembalikan pesan kesalahan NIK yang spesifik, atau null kalau valid.
/// Format NIK: PP KK CC DD MM YY SSSS (provinsi, kab/kota, kecamatan,
/// tanggal lahir [+40 untuk perempuan], bulan, tahun, nomor urut).
String? nikError(String raw) {
  final trimmed = raw.replaceAll(' ', '');
  if (trimmed.isEmpty) return 'Enter your 16-digit NIK';
  if (digitsOnly(trimmed).length != trimmed.length) return 'NIK can only contain digits';
  if (trimmed.length != 16) return 'NIK must be 16 digits (now ${trimmed.length})';

  final province = int.parse(trimmed.substring(0, 2));
  var day = int.parse(trimmed.substring(6, 8));
  final month = int.parse(trimmed.substring(8, 10));
  final serial = int.parse(trimmed.substring(12, 16));

  if (!_provinceCodes.contains(province)) {
    return 'The first 2 digits (province code) are not valid';
  }
  if (day > 40) day -= 40; // perempuan
  if (day < 1 || day > 31) {
    return 'Digits 7–8 (birth date) are not valid. Use 01–31, or 41–71 for women';
  }
  if (month < 1 || month > 12) {
    return 'Digits 9–10 (birth month) must be 01–12';
  }
  if (serial == 0) return 'The last 4 digits cannot be 0000';
  return null;
}

bool isValidNik(String raw) => nikError(raw) == null;

/// NIB (Nomor Induk Berusaha) 13 digit.
bool isValidNib(String raw) {
  final s = digitsOnly(raw);
  return s.length == 13 && s == raw.replaceAll(RegExp(r'\s'), '');
}

/// NPWP 15 atau 16 digit (titik/strip diabaikan).
bool isValidNpwp(String raw) {
  final s = digitsOnly(raw);
  return s.length == 15 || s.length == 16;
}

bool isValidAccountNumber(String raw) {
  final s = raw.replaceAll(RegExp(r'\s'), '');
  return RegExp(r'^[0-9]{8,16}$').hasMatch(s);
}

String _normalizeName(String s) {
  final tokens = s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z\s]'), ' ')
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty)
      .toList()
    ..sort();
  return tokens.join(' ');
}

/// Nama pemilik rekening harus sama dengan nama di KTP (urutan kata & huruf besar diabaikan).
bool namesMatch(String a, String b) {
  final na = _normalizeName(a);
  return na.isNotEmpty && na == _normalizeName(b);
}

String maskNik(String nik) {
  final s = digitsOnly(nik);
  if (s.length < 8) return s;
  return '${s.substring(0, 4)}${'*' * (s.length - 8)}${s.substring(s.length - 4)}';
}

String maskAccount(String number) {
  final s = number.replaceAll(RegExp(r'\s'), '');
  if (s.length <= 4) return s;
  return '${'*' * (s.length - 4)}${s.substring(s.length - 4)}';
}

const vendorBanks = [
  'BCA',
  'BRI',
  'BNI',
  'Mandiri',
  'BSI',
  'CIMB Niaga',
  'Permata',
  'Bank Jago',
  'SeaBank',
];

/// Alasan penolakan yang biasa dipakai tim verifikasi (dipakai di tombol demo).
const vendorRejectReasons = [
  'The ID photo is blurry or unreadable.',
  'The selfie does not match the ID photo.',
  'The bank account holder does not match the name on the ID.',
  'The business document (NIB) could not be verified.',
  'The storefront photo does not match the address.',
];
