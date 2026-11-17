# Log Vibe Coding & Kolaborasi AI: Kandang Telur

Pencatatan prompt penting, output AI, dan revisi mandiri sesuai ketentuan PRD Bagian 12 & 13.

---

## Log Anggota B

### Sesi 1: Penyiapan Lingkungan, Model Subtask, & Keystore SHA-1 (Hari 1)
- **Prompt:**
  > "Jalankan git checkout, git pull, flutter pub get, dan keytool untuk menampilkan kode SHA-1 dari debug.keystore. Baca PRD lalu jelaskan pembagian tugas dan milestone Orang B."
- **Hasil AI:**
  - Dependensi terpasang, kode SHA-1 dan SHA-256 diperoleh untuk pendaftaran Firebase, serta pemetaan tugas dan milestone Orang B dipaparkan secara rinci.
- **Revisi Mandiri:**
  - Memastikan model `Subtask` di `lib/models/subtask.dart` selaras dengan kebutuhan detail telur dan aturan bisnis PRD.

---

## Orang C — Notifikasi dan History

### Hari 1 — 16 November 2026

**Prompt:** Buat `NotificationService` untuk inisialisasi `flutter_local_notifications`, timezone perangkat, channel "Pengingat Telur", permintaan izin Android 13, dan notifikasi tes. Tambahkan tombol tes sementara di tab History.

**Hasil:** Service, ikon notifikasi Android, inisialisasi di `main.dart`, dan tombol tes di History.

**Revisi manual:** Menyesuaikan API `flutter_local_notifications` 22.3.3 yang memakai named parameter, memilih drawable `ic_notification`, dan memisahkan permintaan izin dari penjadwalan. Menambahkan fallback `Etc/GMT` karena emulator mengembalikan nama zona waktu `GMT` yang tidak ada di database `timezone`.
