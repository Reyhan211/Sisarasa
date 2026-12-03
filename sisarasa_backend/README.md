# SisaRasa — Backend REST API (Laravel + Laragon)

Backend untuk aplikasi Flutter **SisaRasa** (marketplace makanan sisa). Dibuat dengan membaca kode di
`lib/` aplikasi Anda, jadi nama field, aturan bisnis, dan alurnya mengikuti yang sudah ada di frontend:
keranjang → checkout → pesanan (`paid / completed / expired / cancelled`), pembatalan 10 menit,
paket harian, verifikasi penjual (KTP/NIB), pendapatan (potongan platform 10%), penarikan minimal Rp 50.000, dll.

Isi zip ini adalah **file tambahan** untuk proyek Laravel baru (bukan seluruh folder Laravel):
`app/`, `config/sisarasa.php`, `database/migrations/` (17 file), `database/seeders/`, `routes/`, `bootstrap/app.php`.

**Kebutuhan:** Laragon (PHP 8.2+ dan **MySQL/MariaDB**), Composer, Laravel 11 atau 12.
> Pakai MySQL/MariaDB, bukan SQLite: pencarian jarak (Haversine) dan filter diet memakai fungsi SQL MySQL.

---

## 1. Pasang di Laragon

1. Jalankan Laragon → **Start All** (Apache/Nginx + MySQL).
2. Buat proyek: klik kanan Laragon → **Quick app → Laravel** → beri nama `sisarasa-api`.
   Hasilnya `C:\laragon\www\sisarasa-api` dan alamat `http://sisarasa-api.test`.
   (Atau di Terminal Laragon: `composer create-project laravel/laravel sisarasa-api`.)
3. Buat database kosong bernama `sisarasa` (HeidiSQL di Laragon, atau `mysql -u root -e "CREATE DATABASE sisarasa CHARACTER SET utf8mb4"`).
4. Buka Terminal Laragon di folder proyek, pasang Sanctum + file `routes/api.php`:
   ```bash
   php artisan install:api
   ```
   Jika diminta menjalankan migrasi, jawab **no** (kita migrasi nanti).
5. **Salin isi zip ini ke dalam proyek**, timpa file yang sudah ada (`app/Models/User.php`, `bootstrap/app.php`, `routes/api.php`, `routes/console.php`, `app/Http/Controllers/Controller.php`).
6. Buka `.env` dan terapkan isi `.env.additions.example` (database, `APP_URL`, `APP_TIMEZONE=Asia/Jakarta`, dll).
7. Jalankan:
   ```bash
   php artisan storage:link
   php artisan migrate --seed
   ```
   `--seed` mengisi kategori, kupon `SISA10` & `HEMAT5K`, 8 toko contoh (sama dengan `mock_data.dart`),
   akun admin, dan akun demo `user@email.com` / `Password123` (HP sudah terverifikasi, hanya saat `APP_ENV=local`).
8. Scheduler (membuat pesanan otomatis *expired* dan mereset stok paket harian). Biarkan terbuka di terminal terpisah:
   ```bash
   php artisan schedule:work
   ```
9. Tes: buka `http://sisarasa-api.test/api/ping` → `{"app":"SisaRasa","status":"ok",...}`

### Mengulang dari awal
```bash
php artisan migrate:fresh --seed
```

---

## 2. Menyambungkan dari Flutter

- Base URL: `http://sisarasa-api.test/api/v1` (di browser/PC).
- **Emulator Android** tidak mengenal `.test`. Jalankan `php artisan serve --host=0.0.0.0 --port=8000`
  lalu pakai `http://10.0.2.2:8000/api/v1`. HP asli: pakai IP LAN PC, mis. `http://192.168.1.10:8000/api/v1`.
- Untuk HTTP (bukan HTTPS) saat development, tambahkan di `AndroidManifest.xml`:
  `android:usesCleartextTraffic="true"` pada tag `<application>`.
- Semua request: header `Accept: application/json`; endpoint yang butuh login:
  `Authorization: Bearer <token>`. Simpan token pakai `flutter_secure_storage`.
- Paket yang disarankan: `dio` atau `http`, `flutter_secure_storage`.
- **Perbedaan tipe data**: `id` dari server berupa **angka** (di Flutter sekarang `String`, gunakan `.toString()`);
  `color` berupa int ARGB (`Color(json['color'])`); waktu dalam ISO-8601 dengan zona (`DateTime.parse`).
- Format respons: objek tunggal `{"data": {...}}`, daftar `{"data": [...], "links": {...}, "meta": {...}}`,
  error validasi `422 {"message": "...", "errors": {"field": ["..."]}}`.

### Alur yang perlu diubah di Flutter (menggantikan TODO di kode)
| Di aplikasi | Endpoint |
|---|---|
| `register_screen` TODO | `POST /auth/register` lalu `POST /auth/email/verify` (token ada di respons verify) |
| `login_screen` TODO | `POST /auth/login` (`403` + `code: EMAIL_UNVERIFIED` → arahkan ke layar OTP) |
| `otp_screen` (email) | `POST /auth/email/send-code`, `POST /auth/email/verify` |
| `otp_screen` (HP) | `POST /profile/phone/send-code`, `POST /profile/phone/verify` |
| `checkout_screen` TODO | `POST /checkout/quote`, `POST /checkout` |
| `report_sheet` / `store_report_sheet` TODO | `POST /orders/{id}/report`, `POST /stores/{id}/report` |
| `vendor_state.apply` TODO | `POST /vendor/application` (multipart) |
| `vendor_state.withdraw` TODO | `POST /vendor/withdraw` |
| `account_privacy` TODO (hapus akun) | `DELETE /profile` (`password`, `confirm=DELETE`) |

---

## 3. Daftar endpoint (`/api/v1`)

**Auth** — `POST auth/register` (name, email, password, password_confirmation) · `POST auth/login` (email, password, remember) ·
`POST auth/email/send-code` · `POST auth/email/verify` (email, code) · `POST auth/logout` · `GET auth/me`

**Katalog (publik)** — `GET categories` · `GET stores` · `GET stores/{id}` · `GET stores/{id}/reviews`
Parameter `GET stores`: `q`, `categories[]`, `section` (`nearby|ending_soon|best_deals|top_rated`), `sort`
(`nearest|biggest_discount|top_rated|lowest_price`), `max_price`, `min_rating`, `max_distance`, `only_available`,
`lat`+`lng` (server menghitung `distance_km`), `diets[]`, `apply_preferences=1` (pakai radius & diet dari pengaturan), `per_page`.

**Profil** — `GET/PUT profile` · `POST profile/phone/send-code` · `POST profile/phone/verify` · `GET profile/export` · `DELETE profile`
**Pengaturan** — `GET/PUT settings` · `GET/POST addresses` · `DELETE addresses/{id}` · `PUT addresses/{id}/default`
**Favorit** — `GET favorites` · `POST favorites/{store}/toggle` · `DELETE favorites/{store}`
**Pesanan** — `POST checkout/quote` · `POST coupons/validate` · `POST checkout` · `GET orders` · `GET orders/{id}` ·
`POST orders/{id}/cancel` · `POST orders/{id}/report` · `POST orders/{id}/review`
**Ulasan** — `PUT/DELETE reviews/{id}` · `POST stores/{id}/report`
**Notifikasi** — `GET notifications` · `POST notifications/{id}/read` · `POST notifications/read-all` · `DELETE notifications/{id}` · `DELETE notifications`

**Penjual** (`/vendor/...`)
- Pendaftaran: `GET application`, `POST application` (multipart: foto `ktp`, `selfie`, `storefront`)
- Setelah disetujui: `GET store`, `POST store` (telepon, deskripsi, diets, is_open, lat/lng, foto), `PUT store/hours`
- Paket: `GET/POST packages`, `POST packages/{id}` (edit), `PUT packages/{id}/stock`, `DELETE packages/{id}`
- Pesanan: `GET orders`, `POST orders/complete` (`code`: SR-1001), `POST orders/{id}/reject`
- Uang: `GET earnings`, `GET payouts`, `POST withdraw`
- Ulasan: `GET reviews`, `PUT reviews/{id}/reply`, `DELETE reviews/{id}/reply`

**Admin** (akun `is_admin`) — `GET admin/vendor-applications?status=pending` · `GET .../{id}` ·
`GET .../{id}/documents/{ktp|selfie|storefront}` · `POST .../{id}/approve` · `POST .../{id}/reject` (`reason`)

---

## 4. Keputusan desain yang perlu Anda tahu

- **Keranjang tetap di aplikasi** (seperti sekarang). Server hanya menerima isi keranjang saat `checkout`.
- **Checkout** mengunci baris paket (`FOR UPDATE`) agar stok tidak bisa terjual dua kali, memeriksa jam pickup
  (`enforce_window`), maks 5 porsi/paket, dan melarang membeli dari toko sendiri. Satu checkout → satu `payment` → satu pesanan per paket.
- **Pembayaran masih `fake`** (langsung lunas), sama seperti TODO Midtrans di aplikasi. `app/Services/PaymentGateway.php`
  adalah antarmuka untuk menambahkan Midtrans nanti (pesanan sebaiknya dibuat setelah webhook `settlement`).
- **Penarikan dana** hanya mencatat `vendor_payouts` berstatus `processing`; belum ada transfer bank nyata.
- **OTP HP** ditulis ke `storage/logs/laravel.log` (belum ada gateway SMS/WhatsApp). OTP email lewat `MAIL_MAILER`.
- **Dokumen KTP/selfie/foto toko** disimpan di disk **privat** (`storage/app/private`), NIK & nomor rekening **dienkripsi**
  di database, dan satu NIK tidak bisa dipakai akun lain. Admin melihat dokumen lewat endpoint ber-token.
- Rating toko dihitung dari tabel `reviews`, jadi toko contoh menampilkan jumlah ulasan sesuai data seed (bukan angka 128/214 di mock).
- Belum ada: lupa password (di aplikasi masih "coming soon"), login Google/Facebook, panel web admin, push notification (FCM).

## 5. Keamanan sebelum production
`OTP_SHOW_DEMO_CODE=false`, `APP_DEBUG=false`, ganti `ADMIN_PASSWORD`, pakai HTTPS, atur `MAIL_*` dan gateway SMS,
dan jangan jalankan `DemoUserSeeder` (otomatis hanya di `APP_ENV=local`).

> Catatan pengujian: seluruh file PHP sudah lolos `php -l`, dan `Validators` (NIK/HP/NIB/rekening) sudah diuji unit.
> Lingkungan tempat kode ini ditulis tidak punya akses Packagist, jadi alur penuh (migrasi + endpoint) belum
> dijalankan terhadap Laravel & MySQL sungguhan — jalankan `php artisan migrate --seed` dan coba endpoint di atas;
> jika ada error, kirim pesannya ke saya.
