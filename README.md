# SisaRasa

Aplikasi mobile (Flutter) untuk **menyelamatkan makanan sisa**. Toko dan restoran menjual paket makanan layak konsumsi dengan harga lebih murah, pembeli memesan lewat aplikasi lalu mengambilnya di toko dengan kode QR.

> **Status:** prototipe frontend. Seluruh data masih berupa data contoh (mock) di `lib/data/mock_data.dart`. Belum terhubung ke backend.

## Fitur

**Untuk pembeli**
- Onboarding, daftar, masuk, dan verifikasi OTP
- Beranda berisi toko terdekat, kategori, bagian khusus, pencarian, dan filter
- Peta toko (OpenStreetMap) dan pemilihan lokasi
- Detail toko, favorit, ulasan, dan laporan toko
- Keranjang, checkout, dan riwayat pesanan dengan kode QR pengambilan
- Pengingat pickup lewat notifikasi lokal
- Profil: edit profil, alamat, metode pembayaran, preferensi makanan, pengaturan notifikasi, privasi akun, bantuan, dan halaman legal

**Untuk penjual (vendor)**
- Pendaftaran toko dengan foto
- Kelola paket makanan, jam buka, lokasi, dan data toko
- Daftar pesanan dan detail pesanan
- Scan kode QR pembeli saat pengambilan
- Pendapatan dan ulasan

## Teknologi

| Kebutuhan | Paket |
|---|---|
| State management | `flutter_riverpod` |
| Navigasi | `go_router` |
| Peta dan lokasi | `flutter_map`, `latlong2`, `geolocator` |
| QR code | `qr_flutter` (buat), `mobile_scanner` (scan) |
| Notifikasi | `flutter_local_notifications`, `timezone` |
| Penyimpanan lokal | `shared_preferences` |
| Lain-lain | `image_picker`, `url_launcher`, `intl` |

Font: Plus Jakarta Sans (disertakan di `assets/fonts`).

## Persyaratan

- Flutter dengan Dart SDK `^3.13.2`
- Android Studio / Xcode sesuai platform yang dituju
- Koneksi internet (peta memuat tile dari internet)

## Menjalankan

```bash
git clone https://github.com/Reyhan211/Sisarasa.git
cd Sisarasa
flutter pub get
flutter run
```

Menjalankan tes:

```bash
flutter test
```

Untuk membuat ulang ikon aplikasi dan splash screen:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Struktur proyek

```
lib/
├── main.dart            # titik masuk aplikasi
├── providers.dart       # provider global (keranjang, pesanan, favorit, toko, dll.)
├── core/                # router, tema, util, geolokasi, pengingat, launcher
├── data/                # model, data contoh, filter toko
└── features/
    ├── auth/            # masuk, daftar, OTP
    ├── home/            # beranda, kategori, filter, kartu toko
    ├── store/           # detail toko, ulasan, laporan
    ├── cart/            # keranjang
    ├── order/           # checkout, daftar dan detail pesanan
    ├── favorites/       # toko favorit
    ├── map/             # peta toko
    ├── location/        # pemilihan lokasi
    ├── notifications/   # notifikasi
    ├── profile/         # profil dan pengaturan
    ├── vendor/          # fitur penjual
    ├── onboarding/      # splash dan onboarding
    ├── legal/           # syarat dan privasi
    └── shell/           # navigasi bawah
```

## Identitas aplikasi

| | |
|---|---|
| Nama paket Dart | `sisarasa` |
| Application ID Android | `com.example.sisarasa_frontend` |
| Nama tampilan | SisaRasa |

Application ID masih memakai `com.example`. Ganti ke domain milik sendiri sebelum dirilis ke Play Store atau App Store.

## Rencana

- Hubungkan ke backend (REST API) menggantikan data contoh
- Autentikasi dan pembayaran sungguhan
- Ganti Application ID sebelum rilis

## Lisensi

Font Plus Jakarta Sans memakai lisensi masing-masing (lihat `assets/fonts/PlusJakartaSans_LICENSE.txt`). Lisensi untuk kode proyek ini belum ditentukan.
