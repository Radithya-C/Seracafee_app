# SeraCafee (Flutter)

Frontend Flutter untuk backend SeraCafee (Express + MySQL + Cloudinary). Tiga role: customer, cashier, admin.

## Setup (sekali saja)

Folder ini berisi `lib/` dan `pubspec.yaml`. Folder platform (android/ dll) dibuat oleh Flutter:

```bash
cd seracafee_app
flutter create --org com.seracafee --project-name seracafee_app .
rm -f test/widget_test.dart      # test bawaan memakai app counter dan akan error
flutter pub get
```

Jangan menimpa `lib/` dan `pubspec.yaml` saat `flutter create` (aman: perintah di atas hanya menambah file yang belum ada).

### Android

1. `android/app/src/main/AndroidManifest.xml`
   - Di dalam `<manifest>` (di luar `<application>`), pastikan ada:
     `<uses-permission android:name="android.permission.INTERNET"/>`
   - Di tag `<application ...>` tambahkan: `android:usesCleartextTraffic="true"`
     (diperlukan karena backend lokal memakai `http://`, bukan https).
2. `android/app/build.gradle` (atau `.kts`): pastikan `minSdk` minimal **23**
   (dibutuhkan flutter_secure_storage).

## Menjalankan

Backend berjalan di port **4000**.

- Emulator Android (default, otomatis memakai `http://10.0.2.2:4000`):
  `flutter run`
- HP fisik (satu Wi-Fi dengan komputer; ganti IP dengan IP LAN komputermu):
  `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:4000`
- Backend yang sudah di-deploy:
  `flutter run --dart-define=API_BASE_URL=https://domain-kamu.com`

Pastikan firewall komputer mengizinkan koneksi masuk ke port 4000 bila memakai HP fisik.

## Akun

Registrasi dari aplikasi hanya membuat akun **customer**. Akun admin/cashier harus
diatur di database (kolom `role` pada tabel `users`).

## Pemetaan fitur ke endpoint

| Fitur | Endpoint |
|---|---|
| Login / registrasi / pulihkan sesi | `POST /api/auth/login`, `POST /api/auth/register`, `GET /api/auth/profile` |
| Menu, kategori (customer) | `GET /api/products`, `GET /api/categories` |
| Checkout | `POST /api/orders` lalu `POST /api/payments` |
| Riwayat pesanan customer | `GET /api/orders/my` |
| Dashboard | `GET /api/dashboard` |
| Pesanan staf | `GET /api/orders`, `GET /api/orders/:id`, `PUT /api/orders/:id/status` |
| Pembayaran staf | `GET /api/payments`, `PUT /api/payments/:id/confirm` |
| Produk (admin) | `POST/PUT/DELETE /api/products` (multipart, field `image`) |
| Kategori (admin) | `POST/PUT/DELETE /api/categories` |
| Pengaturan toko | `GET/PUT /api/settings` |

## Batasan yang berasal dari backend (bukan bug aplikasi)

- Customer tidak bisa melihat item pesanan maupun status pembayaran (endpoint hanya untuk admin/kasir).
  Aplikasi menampilkan metode pembayaran yang dicatat di perangkat; status lunas dikonfirmasi kasir.
- Pencarian dan filter kategori dilakukan di aplikasi (backend tidak punya query parameter).
- Keranjang disimpan lokal per akun; total akhir pesanan dihitung backend.
- Produk yang pernah dipesan tidak bisa dihapus (FK). Gunakan saklar ketersediaan.
- Logo toko diisi lewat URL (backend tidak menyediakan upload logo).
- Pembayaran QRIS hanya dicatat; tidak ada integrasi payment gateway.

## Struktur

```
lib/
  core/ (config, theme, network, storage, utils)
  models/  services/  providers/  widgets/  routes/
  screens/ (auth, customer, staff, admin)
```
