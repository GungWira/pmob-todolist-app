# Ergon

Aplikasi to-do list Flutter. Tugas berjalan ditampilkan dengan ilustrasi progres, lalu berubah menjadi penanda selesai saat diselesaikan. Data tersimpan di Firestore dan pengingat berjalan sebagai notifikasi lokal di Android.

## Screenshot

| Tugas                                                              | Detail                                                                 | Riwayat                                                                |
| ------------------------------------------------------------------ | ---------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| <img src="docs/screenshots/tugas.png" width="240" alt="Tab Tugas"> | <img src="docs/screenshots/detail.png" width="240" alt="Detail tugas"> | <img src="docs/screenshots/riwayat.png" width="240" alt="Tab Riwayat"> |

## Fitur

- Login dan daftar dengan email atau Google.
- Tambah, edit, dan hapus tugas dengan konfirmasi.
- Deadline, prioritas, dan pengingat 5, 10, 30, atau 60 menit sebelum deadline.
- Subtask dengan progress bar dan tahap retakan telur.
- Ringkasan tugas selesai hari ini beserta ilustrasi anak ayam.
- Selesaikan tugas dengan animasi konfeti, tap-to-skip, pencatatan waktu pengerjaan, dan Detail hanya-baca.
- Riwayat tugas selesai: streak harian, rekor tercepat/terlama, filter Semua / 7 hari / Bulan ini, dan label terlambat.
- Notifikasi pengingat dan deadline, dijadwalkan ulang saat app dibuka, serta dibatalkan saat tugas selesai, dihapus, atau logout.
- Sinkronisasi Firestore dengan cache offline dan banner saat data masih dari cache.
- Mode Terang & Mode Gelap tersinkron per akun.

## Akun demo

- Email: `demo.kandang@example.com`
- Password: `demo123456`

Akun ini sudah berisi data contoh untuk melihat tab Tugas dan Riwayat.

## Cara pakai

1. Masuk dengan akun demo, akun Google (pada APK Release), atau daftar akun baru.
2. Di tab **Tugas**, tekan **Tugas baru**.
3. Isi judul, deadline, pengingat, prioritas, dan subtask bila diperlukan, lalu simpan.
4. Tap kartu tugas untuk membuka Detail, mencentang subtask, atau menyelesaikan tugas.
5. Setelah tugas selesai, buka tab **Riwayat** untuk melihat streak, rekor, dan daftar tugas yang dikelompokkan per tanggal.
6. Gunakan filter **Semua**, **7 hari**, atau **Bulan ini**. Tap item Riwayat untuk membuka Detail hanya-baca.
7. Dari tab **Profil**, atur Mode Gelap, default pengingat, atau tekan **Keluar** untuk keluar dan membatalkan semua notifikasi lokal.

## Menjalankan proyek (Untuk Dosen / Penguji / Developer)

Prasyarat: **Flutter 3.x** dan **Android SDK** (emulator atau HP Android).

Proyek ini **tidak membutuhkan file `.env`**. Konfigurasi Firebase (`lib/firebase_options.dart` dan `android/app/google-services.json`) sudah tersedia di repositori sehingga proyek bisa langsung dijalankan:

```bash
git clone https://github.com/GungWira/pmob-todolist-app.git
cd pmob-todolist-app
flutter pub get
flutter run
```

Catatan penting saat menjalankan dari source code:

- **Platform:** jalankan di **emulator atau HP Android**. Notifikasi lokal dan Login Google tidak didukung di web/desktop, dan konfigurasi Firebase tidak menargetkan iOS.
- **Notifikasi Android:** izinkan notifikasi saat diminta pertama kali. Pada Android 12 ke atas, izinkan juga _Alarms & reminders_ agar jadwal tepat waktu.
- **Login Email & akun demo:** langsung berjalan tanpa konfigurasi tambahan.
- **Login Google di mode debug:** Google memverifikasi **SHA-1** dari `debug.keystore` laptop yang membangun aplikasi. Jika menjalankan `flutter run` dari laptop baru yang SHA-1-nya belum terdaftar di Firebase Console, Login Google akan gagal (`DEVELOPER_ERROR`). Untuk menguji Login Google secara langsung tanpa setup SHA-1, install **APK Release** dari halaman **GitHub Releases** repositori ini (atau gunakan akun demo email di atas).

## Build APK Release & Konfigurasi Login Google untuk Pengguna Umum

Agar **siapa pun di HP Android mana pun** dapat menggunakan Login Google pada APK yang dibagikan (tanpa mendaftarkan perangkat masing-masing), APK harus ditandatangani dengan **1 Release Keystore** yang SHA-1-nya terdaftar di Firebase dan OAuth Consent Screen sudah dipublikasikan.

### 1. Buat Release Keystore (cukup sekali per proyek)

Jalankan perintah berikut di root proyek:

```bash
keytool -genkeypair -v \
  -keystore android/app/upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias ergon
```

Salin template `android/key.properties.example` menjadi `android/key.properties`, lalu isi password yang Anda buat:

```properties
storePassword=PASSWORD_KEYSTORE_ANDA
keyPassword=PASSWORD_KEY_ANDA
keyAlias=ergon
storeFile=upload-keystore.jks
```

> **Keamanan:** `android/key.properties`, `*.jks`, dan `*.keystore` sudah masuk `.gitignore`. **Jangan pernah commit file keystore atau password ke GitHub**, namun simpan cadangannya (_backup_) di tempat aman. Jika `android/key.properties` tidak ada (misalnya saat orang lain clone repo ini), `android/app/build.gradle.kts` otomatis fallback ke debug signing agar build tidak error.

### 2. Daftarkan SHA-1 & SHA-256 Release ke Firebase

1. Tampilkan fingerprint dari keystore release:
   ```bash
   keytool -list -v -keystore android/app/upload-keystore.jks -alias ergon
   ```
2. Salin nilai **SHA1** dan **SHA256**.
3. Buka **Firebase Console → Project Settings → Your apps (Android `com.example.todolistapp`) → Add fingerprint**, lalu tambahkan keduanya.
4. **Download ulang `google-services.json`** terbaru dari Firebase Console dan timpa file `android/app/google-services.json`.

### 3. Publikasikan OAuth Consent Screen (Agar Semua Akun Google Bisa Masuk)

1. Buka **Google Cloud Console** untuk project `chicky-todoapp`.
2. Masuk ke **Google Auth Platform → Audience** (atau **APIs & Services → OAuth consent screen**).
3. Jika status masih **Testing**, klik **Publish App** agar menjadi **In Production** sehingga akun Google umum (di luar daftar _Test users_) dapat login.

### 4. Build APK Release & Upload ke GitHub Releases

```bash
flutter build apk --release
```

File APK hasil build berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Unggah file `app-release.apk` tersebut ke tab **Releases → Draft a new release** di GitHub (misalnya tag `v1.0.0`) agar dosen, penguji, atau pengguna umum dapat langsung mengunduh dan memasang aplikasi lengkap dengan Login Google aktif.

## Struktur folder

```text
lib/
  models/       Task dan Subtask
  providers/    AuthProvider, TaskProvider, dan SettingsProvider
  screens/      SplashGate, Login, Register, Coop, Kandang, Detail, Form, Riwayat, Profil
  services/     Auth, Firestore, dan notifikasi lokal
  theme/        ErgonTheme dan token warna Light/Dark Mode
  widgets/      Kartu tugas, telur flat 2D, animasi selesai, ringkasan, dan komponen UI
```

## Teknologi

- Flutter dan Provider
- Firebase Authentication dan Cloud Firestore
- `flutter_local_notifications` dan `timezone`
- `intl` untuk format tanggal dan durasi

## Dokumentasi

- [docs/design-system.html](docs/design-system.html) — Ergon Design System v2.1 (buka di browser).
- [PROGRESS.md](PROGRESS.md) — catatan progres per hari.
- [AI_LOG.md](AI_LOG.md) — log kolaborasi dengan AI.
- [prd-mobile_app.md](prd-mobile_app.md) — kebutuhan, aturan bisnis, dan milestone tim.
