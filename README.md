# Amore POS Mobile

[![Flutter](https://img.shields.io/badge/Flutter-Material%203-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](https://developer.android.com/)
[![Version](https://img.shields.io/badge/Version-1.0.1%20(%2B2)-4CAF50)](./pubspec.yaml)

Aplikasi kasir mobile untuk **Mie Ayam & Bakso Amore**. Aplikasi ini mendukung pencatatan transaksi, pengelolaan menu dan stok, pengelolaan pesanan, pengeluaran, serta laporan penjualan dalam format PDF dan Excel.

## Fitur Utama

- **Autentikasi kasir**
  - Login dan pemulihan sesi menggunakan Firebase Authentication.
  - Ganti password dan kirim tautan reset password.
- **Dashboard**
  - Ringkasan aktivitas penjualan dan informasi operasional.
- **Transaksi kasir**
  - Pemilihan menu, keranjang pesanan, metode bayar, dan perhitungan kembalian.
  - Pembuatan kode transaksi serta nota PDF berukuran struk 80 mm.
- **Pesanan**
  - Penerimaan pesanan realtime dari Firestore.
  - Status pesanan: menunggu, diproses, diterima, ditolak, atau dibatalkan.
  - Notifikasi dan getaran saat pesanan baru masuk.
- **Manajemen menu**
  - Tambah, ubah, hapus, aktifkan/nonaktifkan menu.
  - Pengelompokan kategori dan unggah foto menu.
- **Manajemen stok**
  - Pemantauan stok porsi, stok maksimum, dan batas minimum.
  - Penambahan stok beserta riwayat perubahan.
- **Pengeluaran**
  - Pencatatan pengeluaran berdasarkan kategori dan keterangan.
- **Laporan**
  - Ringkasan jumlah transaksi, porsi terjual, pendapatan, HPP, perkiraan untung, dan pengeluaran.
  - Ekspor laporan ke PDF dan Excel/XLSX.

## Teknologi

| Komponen | Teknologi |
| --- | --- |
| Framework | Flutter / Material 3 |
| Bahasa | Dart |
| Autentikasi | Firebase Authentication |
| Database aplikasi | Cloud Firestore |
| State management | Provider |
| Penyimpanan lokal | SQLite (`sqflite`) |
| Laporan PDF | `pdf` dan `printing` |
| Laporan Excel | `excel` |
| Berbagi file | `share_plus` |
| Gambar menu | `image_picker` |

> Catatan: kode masih memiliki modul SQLite lama, tetapi alur data utama yang aktif menggunakan Cloud Firestore.

## Persyaratan

- Flutter SDK yang mendukung constraint Dart `^3.13.4`
- Android Studio atau VS Code dengan extension Flutter/Dart
- Android SDK
- JDK 17
- Akun dan proyek Firebase
- Koneksi internet untuk autentikasi dan sinkronisasi Firestore

Untuk Android, GitHub Actions atau sistem build yang menjalankan Gradle perlu menggunakan Java 17.

## Instalasi dan Menjalankan

### 1. Clone repository

```bash
git clone https://github.com/Heema-kama/Amore-POS-Mobile.git
cd Amore-POS-Mobile
```

### 2. Pasang dependency

```bash
flutter pub get
```

### 3. Konfigurasi Firebase

Aplikasi memuat Firebase melalui [`lib/firebase_options.dart`](lib/firebase_options.dart). Untuk Android, konfigurasi tersedia di `android/app/google-services.json`.

Untuk memperbarui atau menambah konfigurasi Firebase pada perangkat lain:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Aktifkan layanan berikut pada Firebase Console:

1. **Authentication**
   - Pilih metode Email/Password.
   - Buat atau daftarkan akun kasir.
2. **Cloud Firestore**
   - Buat database.
   - Sesuaikan Firestore Rules agar hanya akun kasir yang berwenang dapat membaca dan mengubah data.
3. **Google Services**
   - Tambahkan aplikasi platform yang ingin dijalankan dan unduh file konfigurasi platform yang diperlukan.

Pastikan `lib/firebase_options.dart` diperbarui dengan konfigurasi proyek Firebase Anda dan jangan gunakan kredensial produksi milik orang lain pada aplikasi lokal.

### 4. Jalankan aplikasi

Android:

```bash
flutter run -d android
```

Web:

```bash
flutter run -d chrome
```

Windows:

```bash
flutter run -d windows
```

Platform selain Android memerlukan konfigurasi Firebase platform yang sesuai serta pengujian kompatibilitas plugin.

## Struktur Proyek

```text
lib/
├── core/
│   ├── database/       # SQLite dan seeder database lama
│   ├── firebase/       # Helper collection Firestore
│   ├── theme/          # Warna aplikasi
│   ├── utils/          # Formatter, foto, password, dan sesi
│   └── widgets/        # Shell navigasi dan logo
├── features/
│   ├── auth/           # Login dan pengelolaan akun kasir
│   ├── dashboard/      # Ringkasan aplikasi
│   ├── transaksi/      # Keranjang, pembayaran, dan nota
│   ├── pesanan/        # Pesanan realtime
│   ├── menu/           # CRUD dan foto menu
│   ├── stok/           # Stok dan riwayat penambahan
│   ├── pengeluaran/    # Pencatatan pengeluaran
│   └── laporan/        # Ringkasan serta ekspor PDF/Excel
├── app.dart            # Tema dan routing aplikasi
├── firebase_options.dart
└── main.dart           # Inisialisasi Firebase dan Provider
assets/
└── images/
    ├── logo_baru.png
    ├── logo.jpeg
    └── menu/           # Foto default menu
test/
└── widget_test.dart
```

## Penyimpanan Data

Sistem aktif menggunakan collection Firestore berikut:

| Collection | Kegunaan |
| --- | --- |
| `categories` | Kategori menu |
| `menus` | Data menu, harga, foto, dan stok |
| `transactions` | Transaksi penjualan |
| `expenses` | Pengeluaran kasir |
| `stock_logs` | Riwayat penambahan stok |
| `pesanan` | Pesanan masuk dan status pemrosesannya |
| `modal_menu` | Harga modal setiap menu |
| `counters` | Penghitung ID Firestore |

Data menu awal akan dibuat otomatis saat kasir pertama kali login apabila collection `categories` masih kosong. Seeder menambahkan kategori dan menu contoh beserta foto default.

## Alur Penggunaan Singkat

1. Buka aplikasi dan login menggunakan akun Email/Password yang telah terdaftar.
2. Pilih menu **Transaksi** untuk membuat pesanan baru.
3. Tambahkan menu ke keranjang, tentukan jumlah, lalu lanjut ke pembayaran.
4. Pilih metode bayar dan masukkan uang yang diterima untuk transaksi tunai.
5. Cetak atau pratinjau nota PDF setelah transaksi berhasil.
6. Kelola pesanan realtime melalui tab **Pesanan**.
7. Perbarui menu dan stok melalui tab **Menu** dan **Stok**.
8. Catat pengeluaran melalui tombol **Catat Pengeluaran** pada dashboard.
9. Buka tab **Laporan** untuk melihat ringkasan dan mengekspor PDF atau Excel.

## Pengujian

Saat ini repository memiliki file smoke test dasar. Jalankan seluruh pengujian dengan:

```bash
flutter test
```

Untuk analisis statis:

```bash
flutter analyze
```

## Build Release

### APK Android

```bash
flutter build apk --release
```

File APK akan tersedia di `build/app/outputs/flutter-apk/app-release.apk`.

### App Bundle Android

```bash
flutter build appbundle --release
```

File App Bundle akan tersedia di `build/app/outputs/bundle/release/app-release.aab`.

Untuk distribusi produksi, buat application ID, keystore, dan konfigurasi signing release yang khusus untuk project Anda.

## Kontribusi

Kontribusi dipersilakan. Sebelum mengirim perubahan:

1. Buat branch baru untuk fitur atau perbaikan.
2. Jalankan `flutter analyze` dan `flutter test`.
3. Pastikan kredensial Firebase, service account, dan data pribadi tidak masuk ke commit.
4. Buat commit yang jelas dan kirim pull request.
