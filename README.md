# Kandang Telur

Aplikasi to-do list Flutter bertema kandang telur. Tugas berjalan ditampilkan sebagai telur, lalu berubah menjadi anak ayam saat diselesaikan. Data tersimpan di Firestore dan pengingat berjalan sebagai notifikasi lokal di Android.

## Screenshot

| Tugas | Detail | Riwayat |
| --- | --- | --- |
| <img src="docs/screenshots/tugas.png" width="240" alt="Tab Tugas"> | <img src="docs/screenshots/detail.png" width="240" alt="Detail tugas"> | <img src="docs/screenshots/riwayat.png" width="240" alt="Tab Riwayat"> |

## Fitur

- Login dan daftar dengan email atau Google.
- Tambah, edit, dan hapus tugas dengan konfirmasi.
- Deadline, prioritas, dan pengingat 5, 10, 30, atau 60 menit sebelum deadline.
- Subtask dengan progress bar dan tahap retakan telur.
- Ringkasan tugas selesai hari ini beserta ilustrasi anak ayam.
- Selesaikan tugas dengan animasi, pencatatan waktu pengerjaan, dan Detail hanya-baca.
- Riwayat tugas selesai: streak harian, rekor tercepat/terlama, filter Semua / 7 hari / Bulan ini, dan label terlambat.
- Notifikasi pengingat dan deadline, dijadwalkan ulang saat app dibuka, serta dibatalkan saat tugas selesai, dihapus, atau logout.
- Sinkronisasi Firestore dengan cache offline dan banner saat data masih dari cache.

## Akun demo

- Email: `demo.kandang@example.com`
- Password: `demo123456`

Akun ini sudah berisi data contoh untuk melihat tab Tugas dan Riwayat.

## Cara pakai

1. Masuk dengan akun demo atau daftar akun baru.
2. Di tab **Tugas**, tekan **Tugas baru**.
3. Isi judul, deadline, pengingat, prioritas, dan subtask bila diperlukan, lalu simpan.
4. Tap kartu tugas untuk membuka Detail, mencentang subtask, atau menyelesaikan tugas.
5. Setelah tugas selesai, buka tab **Riwayat** untuk melihat streak, rekor, dan daftar tugas yang dikelompokkan per tanggal.
6. Gunakan filter **Semua**, **7 hari**, atau **Bulan ini**. Tap item Riwayat untuk membuka Detail hanya-baca.
7. Dari tab **Profil**, tekan **Keluar** untuk keluar dan membatalkan semua notifikasi lokal.

## Menjalankan proyek

Prasyarat: Flutter 3.x, Android SDK, dan akses ke project Firebase yang dipakai aplikasi.

```bash
flutter pub get
flutter run
```

Untuk notifikasi di Android:

- Izinkan notifikasi saat app meminta akses.
- Di Android 12 ke atas, izinkan alarm dan pengingat tepat waktu agar jadwal tidak meleset.
- Notifikasi lokal tidak didukung di web. Jalankan di emulator atau HP Android.

## Struktur folder

```text
lib/
  models/       Task dan Subtask
  providers/    AuthProvider dan TaskProvider
  screens/      Login, Tugas, Detail, Form, Riwayat, Profil
  services/     Auth, Firestore, dan notifikasi lokal
  widgets/      Kartu tugas, telur, animasi, ringkasan, dan komponen UI
```

## Teknologi

- Flutter dan Provider
- Firebase Authentication dan Cloud Firestore
- flutter_local_notifications dan timezone
- intl untuk format tanggal dan durasi

## Dokumentasi

- [PROGRESS.md](PROGRESS.md) — catatan progres per hari.
- [AI_LOG.md](AI_LOG.md) — log kolaborasi dengan AI.
- [prd-mobile_app.md](prd-mobile_app.md) — kebutuhan dan aturan bisnis aplikasi.
