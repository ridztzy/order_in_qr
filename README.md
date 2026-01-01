# order_in_qr

Aplikasi kasir/restoran berbasis QR untuk mendukung operasional harian restoran.
Aplikasi ini dikembangkan menggunakan Flutter dan digunakan oleh admin/kasir,
sementara pelanggan melakukan pemesanan melalui website yang diakses dari QR pada meja.

Project ini dibuat sebagai bagian dari **Ujian Akhir Semester (UAS)**
mata kuliah **Pengembangan Aplikasi Perangkat Bergerak (PAPB)**.

---

## Gambaran Umum Sistem

Sistem terdiri dari dua bagian utama:

1. **Aplikasi Kasir (Flutter)**  
   Digunakan oleh admin/kasir untuk mengelola menu, meja, order, pembayaran,
   laporan, dan notifikasi.

2. **Website Pemesanan Pelanggan (Pendukung)**  
   Digunakan oleh pelanggan untuk melakukan pemesanan melalui QR meja tanpa
   perlu instalasi aplikasi.

### Alur Singkat Sistem

1. Admin membuat data meja melalui aplikasi kasir.
2. Sistem otomatis menghasilkan QR untuk setiap meja.
3. QR mengarah ke website pemesanan pelanggan.
4. Pelanggan melakukan pemesanan melalui website.
5. Order masuk realtime ke aplikasi kasir.
6. Kasir memproses pembayaran dan memantau status pesanan.
7. Laporan penjualan tersedia otomatis.

---

## Repository dan Demo

- **Aplikasi Kasir (Flutter / PAPB)**  
  https://github.com/ridztzy/order_in_qr

- **Web Pemesanan Pelanggan (Pendukung)**  
  https://github.com/ridztzy/OrderinQR

- **Demo Website Pemesanan Pelanggan**  
  https://orderinqr.vercel.app/r/sayang-1766450731358/t/0606c35b-8fdc-4e3b-846f-8c65e397d317

  https://orderinqr.vercel.app

---

## Fitur Utama Aplikasi Kasir

### Manajemen Menu

- Tambah menu
- Edit menu
- Nonaktifkan menu
- Pindahkan ke sampah
- Hapus permanen

### Manajemen Meja dan QR

- Membuat meja
- Generate QR otomatis
- Edit meja
- Nonaktifkan dan pulihkan meja

### Order

- Order realtime
- Detail order
- Status pesanan
- Scan token pembayaran

### Laporan

- Ringkasan omzet
- Jumlah order
- Item terjual
- Grafik penjualan harian, mingguan, dan bulanan

### Lainnya

- Notifikasi internal
- Pengelolaan pengaturan aplikasi

---

## Teknologi yang Digunakan

- **Flutter** - Aplikasi kasir
- **Riverpod** - State management
- **Supabase** - Database dan realtime service
- **Mobile Scanner** - Scan pembayaran / token

---

## Mulai Cepat (Menjalankan Project)

```bash
flutter pub get
flutter run
```

---

## Struktur Folder (Ringkas)

```
lib/
├── core/
├── features/
│   ├── menu/
│   ├── tables/
│   ├── orders/
│   ├── reports/
│   ├── notifications/
│   └── settings/
```

---

## Langkah Awal: Install Flutter di VS Code (Tanpa Download SDK Manual)

Panduan ini menjelaskan cara install Flutter langsung dari VS Code menggunakan Extension.

### Persyaratan

- OS: Windows / macOS / Linux
- Visual Studio Code sudah terinstall
- Koneksi internet

### 1. Install Flutter Extension

1. Buka VS Code
2. Tekan `Ctrl + Shift + X`
3. Cari Flutter
4. Install extension Flutter (by Dart-Code)  
   Dart akan terinstall otomatis

### 2. Install Flutter SDK Otomatis

1. Tekan `Ctrl + Shift + P`
2. Pilih:

```
Flutter: New Project
```

3. Pilih Application
4. Saat muncul popup:

```
Flutter SDK not found
```

klik Download SDK

VS Code akan:

- Download Flutter SDK
- Setup PATH otomatis
- Konfigurasi Dart dan Flutter

### 3. Cek Instalasi Flutter

```bash
flutter doctor
```

Pastikan Flutter dan Dart sudah terkonfigurasi dengan baik.

### 4. Setup Emulator atau Device

#### Android Emulator

1. Install Android Studio
2. Install Android SDK dan Android Emulator
3. Buat Virtual Device (AVD)

#### Perangkat Android (Opsional)

- Aktifkan Developer Options
- Aktifkan USB Debugging
- Hubungkan HP ke PC

Cek device:

```bash
flutter devices
```

---

## Perintah Flutter Penting

```bash
flutter doctor
flutter run
flutter pub get
flutter clean
```

---

## Catatan

- Repository aplikasi kasir (Flutter) merupakan fokus utama penilaian PAPB.
- Website pemesanan pelanggan berfungsi sebagai pendukung sistem.
- Source code pada repository GitHub sesuai dengan project yang dikumpulkan
  dalam file .rar.

---

## Referensi

- Flutter Extension  
  https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter
- Flutter Documentation  
  https://docs.flutter.dev
