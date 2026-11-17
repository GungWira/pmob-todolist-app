# Log Progres Harian: Kandang Telur

Format pencatatan per anggota tim (2-3 baris per hari: apa yang dikerjakan, kendala, rencana besok).

---

## Anggota B (Subtask, Detail, Menetas, Profil)

### Hari 1
- **Dikerjakan:** Mempelajari PRD dan menyepakati model `Subtask` bersama tim. Menyiapkan daftar SHA-1 debug keystore untuk Google Firebase Auth. Membuat komponen aset visual telur (`EggWidget` di `lib/widgets/egg_widget.dart`) dengan tahapan cangkang utuh, retak sedikit (tahap 1), retak banyak (tahap 2), retak penuh (tahap 3), telur busuk, serta karakter anak ayam.
- **Kendala:** Menentukan styling visual dan kurva retakan CustomPainter agar proporsional dan responsif di berbagai ukuran.
- **Rencana Besok:** Mengembangkan layar `DetailScreen` untuk menampilkan telur dan daftar subtask.
- **Dikerjakan:** Mempelajari PRD dan menyepakati model `Subtask` bersama tim. Menyiapkan daftar SHA-1 debug keystore untuk autentikasi Google Firebase, serta mendiskusikan spesifikasi visual tahapan retakan telur dan anak ayam.
- **Kendala:** Belum ada kendala berarti.
- **Rencana Besok:** Membuat `EggWidget` untuk menampilkan visual telur berbagai tahap retakan (utuh, retak sedikit, retak banyak, busuk, menetas).

---

## Orang C — Notifikasi dan History

### Hari 1 — 16 November 2026

- Menambahkan `NotificationService`: inisialisasi timezone, channel "Pengingat Telur", izin notifikasi Android 13, dan notifikasi tes.
- Menambahkan ikon notifikasi Android `ic_notification.xml` dan tombol "Tes notifikasi" sementara di tab History.
- Build APK debug berhasil dan notifikasi tes sudah muncul di emulator Android setelah izin notifikasi diberikan.
- Memperbaiki zona waktu emulator `GMT` yang tidak dikenali database timezone dengan fallback `Etc/GMT`.
- Rencana besok: penjadwalan pengingat H-menit dan deadline dari model `Task`.
