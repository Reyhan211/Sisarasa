# SisaRasa

Aplikasi marketplace makanan sisa: penjual menjual paket makanan yang masih layak dengan harga lebih murah, pembeli memesan lalu mengambilnya (pickup) di toko. Tujuannya mengurangi makanan terbuang.

Repo ini berisi dua bagian:

| Folder | Isi | Teknologi |
|---|---|---|
| [`sisarasa_frontend`](./sisarasa_frontend) | Aplikasi mobile | Flutter |
| [`sisarasa_backend`](./sisarasa_backend) | REST API | Laravel, Sanctum, MySQL |

## Fitur utama

- Registrasi dan login dengan verifikasi kode OTP
- Katalog toko dengan pencarian, filter (kategori, diet, harga, rating, jarak), dan favorit
- Checkout, kupon, dan riwayat pesanan
- Ulasan dan laporan toko atau pesanan
- Pendaftaran penjual, dashboard penjual (paket, pesanan, pendapatan, ulasan), dan persetujuan oleh admin
- Notifikasi dalam aplikasi

## Prasyarat

- Flutter SDK dan Android Studio atau emulator
- PHP 8.3 atau lebih baru dan Composer
- MySQL atau MariaDB (SQLite tidak didukung karena pencarian jarak dan filter diet memakai fungsi SQL MySQL)
- Di Windows, paling mudah memakai [Laragon](https://laragon.org)

## Menjalankan backend

```bash
git clone https://github.com/Reyhan211/Sisarasa.git
cd Sisarasa/sisarasa_backend

composer install
copy .env.example .env        # macOS/Linux: cp .env.example .env
php artisan key:generate
```

Buat database kosong, lalu sesuaikan `DB_*` di `.env`:

```bash
mysql -u root -e "CREATE DATABASE sisarasa CHARACTER SET utf8mb4"
```

Buat tabel, isi data awal, dan jalankan server:

```bash
php artisan migrate --seed
php artisan storage:link
php artisan serve --host=0.0.0.0 --port=8000
```

Cek di `http://127.0.0.1:8000/api/ping`. Responsnya harus `{"app":"SisaRasa","status":"ok",...}`.

Opsional, untuk pesanan otomatis kedaluwarsa dan reset stok paket harian, jalankan di terminal terpisah:

```bash
php artisan schedule:work
```

Detail endpoint, keputusan desain, dan catatan keamanan ada di [README backend](./sisarasa_backend/README.md).

## Menjalankan frontend

```bash
cd Sisarasa/sisarasa_frontend
flutter pub get
flutter run
```

Alamat API yang dipakai aplikasi perlu disesuaikan dengan tempat backend berjalan:

| Perangkat | Base URL |
|---|---|
| Emulator Android | `http://10.0.2.2:8000/api/v1` |
| HP asli (satu Wi-Fi dengan PC) | `http://<IP-LAN-PC>:8000/api/v1` |

Untuk HTTP (bukan HTTPS) saat development, tambahkan `android:usesCleartextTraffic="true"` pada tag `<application>` di `AndroidManifest.xml`.

## Akun untuk percobaan

Saat `APP_ENV=local`, seeder membuat akun demo `user@email.com` dengan password `Password123`, serta kupon `SISA10` dan `HEMAT5K`. Akun admin dibuat dari `ADMIN_EMAIL` dan `ADMIN_PASSWORD` di `.env`.

Dengan `OTP_SHOW_DEMO_CODE=true`, kode OTP ikut tampil di respons API. Email juga ditulis ke `storage/logs/laravel.log` (`MAIL_MAILER=log`).

## Catatan keamanan

- Jangan pernah meng-commit file `.env`. Pakai `.env.example` sebagai acuan.
- Sebelum production: set `APP_DEBUG=false` dan `OTP_SHOW_DEMO_CODE=false`, ganti `ADMIN_PASSWORD`, dan pakai HTTPS.
- Pembayaran masih berupa `fake` gateway (langsung lunas), dan belum ada transfer dana ke penjual yang sungguhan.

## Status

Proyek dalam tahap pengembangan.
