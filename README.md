<div align="center">

# 💰 DompetKu

### Catat, atur, dan pantau uangmu.

Aplikasi pencatat keuangan pribadi untuk Android, dibuat dengan Flutter.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

</div>

---

## 📱 Tentang Aplikasi

**DompetKu** membantu pengguna mengetahui ke mana uangnya pergi. Catat pemasukan dan pengeluaran dalam hitungan detik, atur batas anggaran per kategori, dan lihat laporan bulanan dalam bentuk grafik. Seluruh data tersimpan **di perangkat pengguna** (SQLite), sehingga aplikasi bisa dipakai tanpa internet.

Proyek ini dibuat untuk **Ujian Akhir Semester mata kuliah Pemrograman Bergerak**, sebagai implementasi dari rancangan UI/UX, navigasi, manajemen data, dan interaksi hardware pada tugas UTS.

## ✨ Fitur

| | Fitur | Keterangan |
|---|---|---|
| 🔐 | **Daftar & Masuk** | Akun lokal, kata sandi disimpan dalam bentuk hash SHA-256 |
| 🏠 | **Dashboard** | Total saldo, pemasukan dan pengeluaran bulan ini, 5 transaksi terbaru |
| ➕ | **Tambah Transaksi** | Pemasukan atau pengeluaran, kategori, tanggal, catatan |
| 🧾 | **Riwayat Transaksi** | Dikelompokkan per tanggal, pencarian, filter jenis, detail, dan hapus |
| 📊 | **Statistik** | Perbandingan pemasukan vs pengeluaran dan grafik donat per kategori |
| 🎯 | **Anggaran** | Batas pengeluaran per kategori dengan bilah kemajuan berwarna |
| 📷 | **Foto Struk** | Simpan bukti transaksi dari kamera atau galeri |
| 📍 | **Lokasi Transaksi** | Catat lokasi lewat GPS (opsional) |
| 🔔 | **Notifikasi** | Pengingat harian dan peringatan anggaran 80% atau terlampaui |
| 👤 | **Profil** | Ubah nama, atur pengingat, keluar akun |

## 📸 Tampilan Aplikasi

<div align="center">
<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-login.png" width="180"><br><sub><b>Login</b></sub></td>
    <td align="center"><img src="docs/screenshots/02-dashboard.png" width="180"><br><sub><b>Dashboard</b></sub></td>
    <td align="center"><img src="docs/screenshots/03-tambah-transaksi.png" width="180"><br><sub><b>Tambah Transaksi</b></sub></td>
    <td align="center"><img src="docs/screenshots/04-transaksi.png" width="180"><br><sub><b>Riwayat</b></sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/05-statistik.png" width="180"><br><sub><b>Statistik</b></sub></td>
    <td align="center"><img src="docs/screenshots/06-anggaran.png" width="180"><br><sub><b>Anggaran</b></sub></td>
    <td align="center"><img src="docs/screenshots/07-profil.png" width="180"><br><sub><b>Profil</b></sub></td>
    <td></td>
  </tr>
</table>
</div>

## 🔌 Interaksi dengan Hardware

| Hardware | Penerapan | Paket |
|---|---|---|
| 📷 **Kamera** | Memotret struk atau bukti transaksi | `image_picker` |
| 📍 **GPS** | Mencatat lokasi saat transaksi dibuat | `geolocator` |
| 🔔 **Notifikasi perangkat** | Pengingat harian dan peringatan anggaran | `flutter_local_notifications` |
| 💾 **Penyimpanan perangkat** | Menyimpan foto struk dan database lokal | `path_provider`, `sqflite` |

## 🛠️ Teknologi

- **Framework:** Flutter (Dart), Material Design 3
- **Database:** SQLite lewat `sqflite`
- **Sesi login:** `shared_preferences`, hash kata sandi dengan `crypto`
- **Format angka & tanggal:** `intl` (locale Indonesia)
- **IDE:** Android Studio

## 🗄️ Desain Database

```mermaid
erDiagram
    KATEGORI ||--o{ TRANSAKSI : "dikelompokkan"
    KATEGORI ||--o{ ANGGARAN : "dibatasi"

    USERS {
        int id PK
        text nama
        text email UK
        text password "hash SHA-256"
    }
    KATEGORI {
        int id PK
        text nama
        text jenis "pemasukan | pengeluaran"
    }
    TRANSAKSI {
        int id PK
        text jenis
        real nominal
        int kategori_id FK
        text tanggal
        text catatan
        text foto_path
        real latitude
        real longitude
    }
    ANGGARAN {
        int id PK
        int kategori_id FK
        real batas
        text bulan "yyyy-MM"
    }
```

## 🗂️ Struktur Proyek

```
dompetku/
├── lib/
│   ├── main.dart                     # Titik masuk, AuthGate, navigasi bawah
│   ├── db/
│   │   └── database_helper.dart      # Skema SQLite dan query
│   ├── models/
│   │   └── transaksi.dart
│   ├── services/
│   │   ├── auth_service.dart         # Daftar, masuk, sesi
│   │   ├── hardware_service.dart     # Kamera dan GPS
│   │   └── notifikasi_service.dart   # Notifikasi lokal
│   ├── screens/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── dashboard_screen.dart
│   │   ├── tambah_transaksi_screen.dart
│   │   ├── transaksi_screen.dart
│   │   ├── statistik_screen.dart
│   │   ├── anggaran_screen.dart
│   │   └── profil_screen.dart
│   └── utils/
│       └── format.dart               # Format rupiah dan tanggal
├── android/                          # Konfigurasi Android
├── docs/                             # Dokumen publikasi dan screenshot
├── pubspec.yaml
└── README.md
```

## 🚀 Cara Menjalankan

**Prasyarat:** [Flutter SDK](https://docs.flutter.dev/get-started/install), Android Studio, dan perangkat Android (atau emulator).

```bash
# 1. Unduh proyek
git clone https://github.com/wanda2305101118-stack/DompetKu-aplikasi-pencatat-keuangan-UAS-Pemrograman-Bergerak-.git
cd DompetKu-aplikasi-pencatat-keuangan-UAS-Pemrograman-Bergerak-

# 2. Pasang dependensi
flutter pub get

# 3. Jalankan di perangkat yang tersambung
flutter run
```

Saat pertama kali dipakai, daftar akun baru dari layar Login. Aplikasi akan meminta izin **lokasi** dan **notifikasi** ketika fitur terkait dipakai.

> Proyek ini memakai *core library desugaring* di `android/app/build.gradle.kts` karena dibutuhkan oleh `flutter_local_notifications`.

## 📦 Unduh APK

File APK tersedia di halaman **[Releases](https://github.com/wanda2305101118-stack/DompetKu-aplikasi-pencatat-keuangan-UAS-Pemrograman-Bergerak-/releases)**. Unduh, lalu pasang di HP Android (izinkan pemasangan dari sumber tidak dikenal bila diminta).

## 📄 Dokumentasi

- [Dokumen Publikasi Aplikasi](docs/Dokumen-Publikasi-DompetKu.pdf): identitas aplikasi, deskripsi, izin, kebijakan privasi, dan checklist publikasi.

## 🔮 Rencana Pengembangan

- Cadangan dan sinkronisasi data ke cloud
- Ekspor laporan ke PDF atau Excel
- Login dengan Firebase Authentication
- Tema gelap

## 👩‍💻 Pengembang

**Wanda Puspita Sari**
Teknik Informatika, Universitas PGRI Madiun (UNIPMA)
Mata kuliah Pemrograman Bergerak

---

<div align="center">
<sub>Dibuat dengan ❤️ dan Flutter untuk tugas UAS Pemrograman Bergerak.</sub>
</div>
