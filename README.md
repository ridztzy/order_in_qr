# order_in_qr

Aplikasi pemesanan restoran berbasis QR untuk kasir dan operasional harian.

## Fitur Utama

- Manajemen menu (tambah, edit, nonaktif, sampah, hapus permanen)
- Manajemen meja dan QR
- Order realtime dan status pesanan
- Laporan penjualan harian/mingguan/bulanan
- Notifikasi internal

## Mulai Cepat (Jalankan Project)

```bash
flutter pub get
flutter run
```

## Struktur Folder (Ringkas)

- lib/features/menu
- lib/features/tables
- lib/features/orders
- lib/features/reports
- lib/features/notifications
- lib/features/settings
- lib/core

## Langkah Awal: Install Flutter di VS Code (Tanpa Download Manual)

Panduan ini menjelaskan cara install Flutter langsung dari VS Code menggunakan Extension, tanpa download SDK manual.

### Persyaratan

- OS: Windows / macOS / Linux
- Visual Studio Code sudah terinstall
- Koneksi internet

### 1. Install Flutter Extension di VS Code

1. Buka VS Code
2. Tekan `Ctrl + Shift + X`
3. Cari Flutter
4. Install extension Flutter (by Dart-Code)
   Dart akan terinstall otomatis

### 2. Install Flutter SDK Otomatis (Recommended)

1. Tekan `Ctrl + Shift + P`
2. Ketik dan pilih:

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

Tunggu sampai selesai (tergantung internet)

### 3. Cek Instalasi Flutter

Buka terminal di VS Code lalu jalankan:

```bash
flutter doctor
```

Pastikan Flutter dan Dart sudah OK.

### 4. Setup Emulator atau Device

#### Android Emulator

1. Install Android Studio
2. Install Android SDK dan Android Emulator
3. Buat Virtual Device (AVD)

#### HP Android (Opsional)

- Aktifkan Developer Options
- Aktifkan USB Debugging
- Hubungkan HP ke PC

Cek device:

```bash
flutter devices
```

### 5. Jalankan Project Flutter

```bash
flutter run
```

Atau klik tombol Run di VS Code.

## Perintah Flutter Penting

```bash
flutter doctor
flutter run
flutter pub get
flutter clean
```

## Referensi

- Flutter Extension: https://marketplace.visualstudio.com/items?itemName=Dart-Code.flutter
- Flutter Docs: https://docs.flutter.dev
