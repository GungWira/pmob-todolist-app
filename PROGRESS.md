# Log Progres Harian: Kandang Telur

Format pencatatan per anggota tim (2-3 baris per hari: apa yang dikerjakan, kendala, rencana besok).

---

## Orang A — Akun, Task, dan Kandang

### Hari 1 — 16 November 2026

- **Dikerjakan:** Menyiapkan project Firebase `chicky-todoapp` (Auth Email/Password dan Google, Firestore, security rules per pengguna), menjalankan `flutterfire configure`, serta membuat repo GitHub beserta struktur folder dan daftar package. Membuat model `Task` dan `Subtask`, inisialisasi Firebase di `main.dart`, lalu menyelesaikan `AuthService`, `AuthProvider`, layar Login, Daftar, Lupa Password, dan AuthGate.
- **Kendala:** Tiga hambatan besar. (1) Security rules masih bawaan locked mode `allow read, write: if false`, sehingga pendaftaran akun menggantung tanpa pesan error dan koleksi `users` tidak pernah terbentuk — baru ketahuan lewat Rules Playground. (2) Build Android gagal total karena Kotlin 2.2.20 tidak kompatibel dengan `firebase-auth` 25.0.0 yang butuh metadata 2.4.0; dinaikkan ke 2.4.0 dan DSL `kotlinOptions` dimigrasikan ke `compilerOptions`. (3) `google_sign_in` v7 mewajibkan `initialize()` dipanggil sebelum `authenticate()`, yang sebelumnya terlewat.
- **Rencana Besok:** `TaskService` dan `TaskProvider` (stream, tambah, ubah, hapus) sebagai titik pertemuan untuk B dan C.

### Hari 2 — 17 November 2026

- **Dikerjakan:** Membuat `TaskService` (stream `users/{uid}/tasks` terurut `createdAt` dan CRUD) serta `TaskProvider` (`tasks`, `loading`, `error`, `listenToTasks`, `stopListening`, CRUD, `generateNotifId`). Provider didaftarkan di `MultiProvider` dan stream dinyalakan/dimatikan mengikuti status login di `SplashGate`. Menambahkan daftar telur sementara di tab Kandang untuk menguji CRUD dengan akun tes. Mereview PR notifikasi dari Orang C, lalu mereview PR titik pertemuan subtask dari Orang B dan memperbaiki temuannya di `TaskProvider`.
- **Kendala:** Setelah PR Orang C ter-merge, `main.dart` memanggil `NotificationService.init()` tanpa pengaman. Karena `flutter_local_notifications` tidak mendukung web, `main()` gagal sebelum `runApp()` dan app menjadi halaman kosong di Chrome — satu-satunya runtime yang tersedia karena belum ada perangkat Android. Diperbaiki dengan membungkusnya `try/catch`. Pada PR Orang B, `hatchTask` belum menolak telur yang sudah menetas (bisa menimpa `hatchedAt` sehingga lama mengeram ter-reset dan ayam pindah tanggal di History) dan `id` subtask masih dipercayakan ke pemanggil, padahal `Subtask.fromMap` punya fallback string kosong sehingga dua subtask berid sama akan tercentang bersamaan. Keduanya diperbaiki sebelum `DetailScreen` dibangun.
- **Terverifikasi:** Login Google berhasil di HP Android asli (Xiaomi, Android 11), begitu pula pengingat H-menit dan deadline dari tombol uji jadwal milik Orang C. Ini pembuktian pertama `signInWithGoogle()` dan `zonedSchedule()`, karena sepanjang hari 1-2 belum ada perangkat Android yang tersambung. Hambatannya bukan kode melainkan lingkungan: `adb` tidak ada di PATH (SDK terpasang lewat Homebrew di lokasi tidak standar) dan mode USB HP masih "hanya mengisi daya", sehingga `flutter devices` tidak melihat perangkatnya sama sekali.
- **Rencana Besok:** Kandang sesungguhnya (daftar telur, kartu, urutan, state kosong) sesuai milestone 7 hari yang baru, lalu Form Telur di hari 4.

### Hari 3 — 18 November 2026

- **Dikerjakan:** Kandang sesungguhnya dan Form Telur utuh. Urutan Kandang Bagian 7 (`coopTasks`) ditaruh di `TaskProvider`; label `incubationLabel`, `remainingLabel`, dan `priorityLabel` ditambahkan ke model `Task`; `widgets/task_card.dart` memakai `EggWidget` milik Orang B; `KandangScreen` punya sapaan, hitungan telur dierami, state kosong, dan ticker 30 detik. Form Telur (`task_form_screen.dart` + `task_form_fields.dart`) menangani tambah, edit, validasi judul 1-60 karakter, deadline tanggal dan jam yang wajib di masa depan saat membuat, pilihan pengingat 5/10/30/60 menit yang hanya aktif bila deadline diisi, prioritas, dan subtask awal maksimal 10. Geser kartu ke kiri untuk hapus dengan dialog konfirmasi. `schedule()` dan `cancel()` milik Orang C sudah dipanggil saat telur disimpan dan dihapus, dan peringatan "waktu pengingat sudah lewat" memakai `isReminderMissed()` buatannya.
- **Kendala:** Empat hal. (1) `schedule()` melempar `UnsupportedError` di web karena `zonedSchedule` tidak didukung di sana, jadi pemanggilannya dibungkus `try/catch` agar menyimpan telur tetap berhasil di Chrome. (2) Format durasi dibutuhkan tiga orang sekaligus (kartu Kandang, Detail, History), jadi ditaruh sebagai getter di model `Task` ketimbang ditulis ulang tiga kali dengan format berbeda. Bagian 11 mewajibkan perubahan model lewat kesepakatan, jadi ini harus dikabarkan walau sifatnya aditif. (3) Form Telur awalnya 343 baris, melewati batas Bagian 12, lalu dipecah menjadi layar (240 baris) dan kumpulan widget field (207 baris). (4) Tap kartu sementara menuju Form Telur mode edit, karena `DetailScreen` milik Orang B baru dikerjakan hari ini; pengalihannya ke Detail dijadwalkan hari 5.
- **Rencana Besok:** Hitungan anak ayam hari ini dan reset harian, telur busuk (status, bagian terpisah di Kandang, hitungan "menetas terlambat"), serta validasi kasus tepi.

### Hari 4 — 19 November 2026

- **Dikerjakan:** Ringkasan harian dan pemisahan tugas terlewat. `TaskProvider` dapat `activeTasks`, `overdueTasks`, dan `completedTodayTasks`. Membuat `widgets/today_summary.dart`: cincin progres dengan angka "{selesai}/{total}" di tengah, barisan ilustrasi anak ayam sebanyak tugas yang selesai hari ini (maksimal 8 lalu "+{n}"), baris jumlah tugas berjalan, dan hitungan tugas yang selesai terlambat. Tab Tugas sekarang berisi sapaan, kartu ringkasan, bagian "Berjalan", dan bagian "Terlewat" terpisah dengan ikon peringatan. Reset harian berjalan sendiri karena hitungannya diturunkan dari `hatchedAt` dibanding tanggal hari ini, dan layar menghitung ulang lewat ticker 30 detik serta `didChangeAppLifecycleState` saat app kembali aktif, sesuai Bagian 7. Pesan setelah menyimpan kini membedakan tiga keadaan: normal, waktu pengingat sudah lewat, dan deadline sudah lewat sehingga tidak ada notifikasi sama sekali.
- **Kendala:** Angka pembagi pada cincin progres tidak ditentukan PRD. Dipilih "selesai hari ini + tugas yang masih berjalan", supaya cincinnya mengukur beban hari ini dan bukan seluruh riwayat yang akan membuat persentasenya mengecil terus seumur pemakaian. Selain itu `dart format lib` kembali memformat tiga file yang tidak tersentuh pekerjaan ini (`main.dart`, `subtask.dart`, `auth_service.dart`), dan dikembalikan dengan `git checkout --` agar diff tetap bersih.
- **Rencana Besok:** Hari 5 adalah hari terakhir sebelum kode dibekukan. Menuntaskan sisa: menyamakan tema warna, merapikan state kosong, dan membuang kode sementara. Memastikan tap kartu sudah menuju Detail milik Orang B.

### Hari 5 — 20 November 2026

- **Dikerjakan:** Hari perapian sebelum kode dibekukan. `coop_screen.dart` dipecah: tinggal shell tiga tab (46 baris), sedangkan layar tab Tugas pindah ke `kandang_screen.dart`. Potongan tampilan yang bisa dipakai bersama diangkat jadi widget sendiri: `empty_state.dart`, `section_header.dart`, `offline_banner.dart`. Parameter mati `_openForm([Task? task])` dibuang karena tap kartu sudah menuju Detail milik Orang B. Tiga `debugPrint` sisa pengembangan dihapus sesuai Bagian 12. Warna chip prioritas kini mengikuti kecerahan tema, bukan `Colors.green/red/orange` mentah. Banner offline Bagian 6.4 dikerjakan tanpa package tambahan, memakai `snapshot.metadata.isFromCache` dari Firestore.
- **Kendala:** Dua hal. (1) Saat kandang benar-benar kosong, layar menampilkan tiga pesan yang semuanya berarti "belum ada apa-apa": "Belum ada tugas hari ini" di kartu ringkasan, "Tidak ada tugas yang berjalan" di baris bawahnya, dan state kosong di bawahnya lagi. Kartu ringkasan sekarang disembunyikan bila benar-benar tidak ada apa pun, jadi state kosong berdiri sendiri. (2) `isFromCache` bernilai benar sesaat pada setiap pembukaan app walau sedang online, karena Firestore menyajikan cache lebih dulu sebelum jawaban server datang. Banner yang dipasang mentah akan berkelip setiap kali app dibuka, jadi pergantian ke status offline ditunda 4 detik dan dibatalkan begitu snapshot dari server tiba.
- **Rencana Besok:** Hari 6 bukan hari ngoding. Integrasi, uji Kriteria Selesai Bagian 16 di HP asli satu per satu, uji isolasi dua akun, dan tes silang fitur rekan.

---

## Anggota B (Subtask, Detail, Menetas, Profil)

### Hari 1 — 16 November 2026
- **Dikerjakan:** Mempelajari PRD dan menyepakati model `Subtask` bersama tim. Menyiapkan daftar SHA-1 debug keystore untuk Google Firebase Auth. Membuat komponen aset visual telur (`EggWidget` di `lib/widgets/egg_widget.dart`) dengan tahapan cangkang utuh, retak sedikit (tahap 1), retak banyak (tahap 2), retak penuh (tahap 3), telur busuk, serta karakter anak ayam.
- **Kendala:** Menentukan styling visual dan kurva retakan CustomPainter agar proporsional dan responsif di berbagai ukuran.
- **Rencana Besok:** Integrasi titik temu subtask & hatch pada `TaskProvider`, serta pengujian visual telur.

### Hari 2 — 17 November 2026
- **Dikerjakan:** Menyelaraskan branch dengan perubahan terbaru dari `main` (`git pull origin main`), mengintegrasikan titik temu Orang B pada `TaskProvider` dengan menambahkan method pengelolaan subtask (`addSubtask`, `toggleSubtask`, `deleteSubtask`) dan penetasan telur (`hatchTask`). Menguji komponen visual `EggWidget` pada berbagai tahapan progres (utuh, retak 1-3, busuk, menetas normal/terlambat).
- **Kendala:** Tidak ada kendala berarti; integrasi dengan `TaskProvider` dari Orang A berjalan mulus dan lolos analisis statis tanpa error.
### Hari 3 — 18 November 2026
- **Dikerjakan:** Menyelaraskan branch dengan `main` terbaru (`git pull origin main`). Membangun layar `DetailScreen` utuh (`lib/screens/detail_screen.dart`): menampilkan visual telur besar (`EggWidget`), informasi detail (tanggal dibuat, deadline, prioritas, lama mengeram), daftar subtask interaktif dengan checkbox, tambah subtask inline (maksimal 10), hapus subtask, serta progress bar retakan otomatis. Mengintegrasikan navigasi tap kartu di `KandangScreen` ke `DetailScreen` dan tombol edit ke `TaskFormScreen`.
- **Kendala:** Menyesuaikan tanda tangan method `addSubtask(taskId, title)` pada `TaskProvider` dari Orang A yang menggenerasi id subtask secara otomatis.
- **Rencana Besok:** Menyempurnakan tombol Selesaikan, pencatatan `hatchedAt`, durasi pengeraman, animasi selesai (`HatchAnimation`), dan mode read-only untuk tugas yang sudah selesai.

### Hari 4 — 19 November 2026
- **Dikerjakan:** Menyelaraskan seluruh teks antarmuka (*copywriting*) pada `DetailScreen` dan `HatchAnimationDialog` dengan panduan PRD Bagian 1 (bahasa to-do list biasa: "Selesaikan", "Lama dikerjakan", "Selesai terlambat", "Terlewat"). Mengimplementasikan tombol "Selesaikan" dengan dialog konfirmasi, penyambungan ke `TaskProvider.hatchTask` dan pembatalan notifikasi via `NotificationService.instance.cancel`, animasi selesai (`HatchAnimationDialog`), ticker 30 detik untuk pembaruan durasi pengeraman secara berkala, serta mode hanya-baca (*read-only*) untuk tugas yang sudah selesai (input subtask dan tombol aksi disembunyikan/dinonaktifkan).
- **Kendala:** Tidak ada kendala berarti; seluruh kode terverifikasi bersih dan lolos analisis statis tanpa warning atau error.
- **Rencana Besok:** Mengembangkan layar Profil (nama, email, tombol Keluar dengan pembatalan notifikasi) dan menuntaskan integrasi akhir sebelum kode dibekukan (*code freeze*).

### Hari 5 — 20 November 2026
- **Dikerjakan:** Membangun layar Profil (`ProfileScreen` di `lib/screens/profile_screen.dart`) utuh: menampilkan info pengguna (nama, email), toggle Mode Gelap (Dark Mode), dropdown pilihan default pengingat (5, 10, 30, 60 menit), indikator status notifikasi, serta tombol Keluar dari Akun dengan dialog konfirmasi yang memanggil `AuthProvider.signOut()`. Membuat `SettingsProvider` (`lib/providers/settings_provider.dart`) dengan sinkronisasi ke Firestore (`users/{uid}`) untuk persistensi pengaturan `darkMode` dan `defaultReminderMinutes`. Mendaftarkan `SettingsProvider` ke `MultiProvider` di `lib/main.dart` dan menghubungkannya dengan konfigurasi `themeMode` dinamis di `MaterialApp`. Memastikan seluruh fitur Orang B tuntas sebelum kode dibekukan (*code freeze*).
- **Kendala:** Tidak ada kendala berarti; seluruh kode diuji dan lolos analisis statis `dart analyze lib` tanpa error maupun warning (0 issues).
- **Rencana Besok:** Hari 6 integrasi menyeluruh, pengujian Kriteria Selesai di perangkat Android fisik bersama tim, dan pengujian isolasi akun.

### Redesign Ergon v2.1 — Milestone B
- **Dikerjakan:** Memperbarui `DetailScreen` (`lib/screens/detail_screen.dart`) dan `ProfileScreen` (`lib/screens/profile_screen.dart`) mengikuti Ergon Design System v2.1 (`ErgonColors`, `ErgonTheme.tabular`, `ErgonCornerTrim`, kartu 1px hairline border, chip status/prioritas, checklist subtask modern, serta grup pengaturan & tombol keluar bergaya Ergon Light/Dark Mode). Memastikan seluruh aset `EggWidget` dan `HatchAnimationDialog` selaras tanpa warna hardcoded bawaan Material.
- **Kendala:** Tidak ada; seluruh perubahan diformat dengan `dart format` dan lolos `flutter analyze lib` (0 error, 0 warning).

---

## Orang C — Notifikasi dan History

### Hari 1 — 16 November 2026

- Menambahkan `NotificationService`: inisialisasi timezone, channel "Pengingat Telur", izin notifikasi Android 13, dan notifikasi tes.
- Menambahkan ikon notifikasi Android `ic_notification.xml` dan tombol "Tes notifikasi" sementara di tab History.
- Build APK debug berhasil dan notifikasi tes sudah muncul di emulator Android setelah izin notifikasi diberikan.
- Memperbaiki zona waktu emulator `GMT` yang tidak dikenali database timezone dengan fallback `Etc/GMT`.
- Rencana besok: penjadwalan pengingat H-menit dan deadline dari model `Task`.

### Hari 2 — 17 November 2026

- Menambahkan `NotificationService.schedule(Task)` dan `cancel(Task)`: membatalkan notifikasi lama, menjadwalkan pengingat dengan `notifId` dan deadline dengan `notifId + 1`, melewati waktu yang sudah lewat, serta menyediakan `cancelAll()` untuk logout.
- Menambahkan pemilihan alarm tepat waktu dengan fallback ke penjadwalan tidak tepat bila izin alarm Android 12+ belum diberikan, serta helper `reminderAt` dan `isReminderMissed` untuk validasi form.
- Menambahkan tombol uji sementara di History untuk menjadwalkan pengingat 1 menit dan deadline 2 menit. Di emulator, kedua notifikasi muncul saat app di background dengan judul dan isi sesuai PRD, lalu tombol batal menghapus notifikasi beserta alarm terjadwal.
- Rencana besok: memanggil `schedule` dan `cancel` dari `TaskProvider` saat telur dibuat, diedit, dihapus, atau menetas.

### Hari 3 — 18 November 2026

- Menambahkan `NotificationService.rescheduleAll()` dan `TaskService.getTasks()` untuk menjadwalkan ulang semua telur dari Firestore saat app dibuka atau login di perangkat baru. `TaskProvider.listenToTasks()` memanggilnya sekali per sesi, membatalkan alarm pending yang sudah tidak relevan, lalu menjadwalkan ulang pengingat dan deadline setiap telur.
- Memastikan `schedule()` dan `cancel()` sudah dipakai Form Telur saat simpan, serta hapus telur di Kandang. Pilihan pengingat 5/10/30/60 menit dan peringatan pengingat yang sudah lewat juga sudah aktif di form.
- Terverifikasi di emulator: task uji mendapat alarm 13:06 dan 13:11; setelah `force-stop` PID hilang dan tidak ada alarm aktif, lalu app dibuka lagi dan kedua alarm yang sama muncul kembali dari Firestore. Tidak ada alarm ganda.
- Kendala: `main` gagal `flutter analyze` karena `DetailScreen` milik Orang B mengimpor `lib/widgets/hatch_animation.dart` yang belum ada. Build dan uji dilakukan dengan stub lokal sementara, lalu stub dihapus agar tidak masuk commit.
- Rencana besok: membatalkan notifikasi saat telur menetas dan menghapus sisa tombol uji, lalu membangun History dasar.

### Hari 4 — 19 November 2026

- Memusatkan pembatalan notifikasi di `TaskProvider`: `hatchTask()` membatalkan notifikasi setelah `hatchedAt` tersimpan, dan `deleteTask()` membatalkan notifikasi setelah dokumen terhapus. Pemanggilan `cancel()` ganda di `KandangScreen` dihapus.
- Mengganti layar Riwayat sementara dengan daftar tugas selesai: dikelompokkan per tanggal terbaru, menampilkan jam selesai, lama pengerjaan, dan label "Terlambat". Filter Semua / 7 hari / Bulan ini berjalan di sisi klien, dan tap item membuka Detail hanya-baca. Tombol uji notifikasi di Riwayat dihapus.
- Menyesuaikan teks notifikasi dengan PRD 8.1 ("Tugas hampir jatuh tempo" dan "Waktunya mengerjakan"), serta menghapus method notifikasi tes yang sudah tidak dipakai.
- Terverifikasi di emulator: filter 7 hari menampilkan 3 tugas, Bulan ini 4, Semua 5; label "Terlambat" muncul pada tugas yang selesai lewat deadline. Alarm dua tugas aktif turun dari 4 menjadi 2 setelah satu tugas menetas, lalu 0 setelah tugas lain dihapus; relaunch tidak memunculkan alarm untuk tugas selesai/terhapus.
- Data uji dibuat lewat Firestore REST untuk menguji pengelompokan tanggal dan filter, lalu dihapus kembali. State kosong "Belum ada tugas yang selesai" juga terverifikasi.
- Rencana besok: streak, rekor tercepat/terlama, grafik 7 hari, dan README.

### Hari 5 — 20 November 2026

- Menambahkan `HistoryStats` di bagian atas Riwayat: streak harian serta rekor tugas tercepat dan terlama. Streak dihitung dari hari ini, atau dari kemarin bila hari ini belum ada tugas selesai. Rekor memakai lama pengerjaan seluruh tugas yang sudah selesai.
- Merapikan Riwayat memakai `EmptyState` bersama dan `SectionHeader` untuk tanggal. Statistik dan filter disembunyikan saat belum ada riwayat; filter yang kosong menampilkan pesan tersendiri.
- Menulis README berisi deskripsi aplikasi, fitur, akun demo, cara pakai, cara menjalankan, struktur folder, dan tiga screenshot: Tugas, Detail, serta Riwayat.
- Membuat akun demo terpisah `demo.kandang@example.com` berisi data contoh agar screenshot bersih tanpa menghapus data akun tes yang sudah ada.
- Terverifikasi di emulator: streak 3 hari, tercepat 45 mnt, terlama 2 h 2 j. Filter 7 hari menampilkan 4 tugas, Bulan ini 5, dan Semua 6; label "Terlambat" serta Detail hanya-baca dari Riwayat juga sesuai.
- `flutter analyze` dan `flutter build apk --debug` lulus.
- Catatan temuan untuk uji silang: Detail tugas selesai masih menampilkan "(Lewat deadline)" bila deadline sudah lewat, meskipun tugas selesai tepat waktu. Ini berada di layar Detail milik Orang B.
- Grafik 7 hari dan tombol Tunda 10 menit tidak dikerjakan karena termasuk fitur yang dipotong pada rencana pemadatan.
- Rencana besok: uji silang lintas anggota, uji dua akun, dan finalisasi sebelum kode dibekukan.

### Hari 6 — 23 November 2026

- **Dikerjakan:** Menarik `main` setelah PR #18 ter-merge, lalu membuat branch `c/finalisasi-day6`. Uji end-to-end di emulator Android API 37: notifikasi deadline "Waktunya mengerjakan" muncul pukul 14:53 tepat saat app di background, pengingat H-5 "Tugas hampir jatuh tempo" muncul pukul 02:55, dan izin runtime `POST_NOTIFICATIONS` di Android 13+ berhasil diminta lewat form. Setelah force-stop dan relaunch, tiga tugas menghasilkan empat alarm tanpa duplikasi; menyelesaikan tugas menghapus alarm pengingat dan deadline-nya, menghapus tugas lewat geser menghapus alarm-nya, dan logout menghapus seluruh alarm.
- **Uji silang:** Riwayat menampilkan kelompok tanggal, label "Terlambat", filter 7 hari/Bulan ini/Semua, Detail hanya-baca, streak, dan rekor. Ringkasan "Selesai hari ini" berubah dari 0 menjadi 2 setelah dua tugas uji diselesaikan. Isolasi dua akun lolos: akun tes hanya melihat "makan", "Telur contoh 16:24", "Tugas coding", dan "belajar"; data demo tidak terlihat. Data uji dihapus kembali lewat REST, demo kembali 9 tugas dengan rekor 45 mnt / 2 h 2 j.
- **Perbaikan:** Detail tugas selesai tidak lagi menampilkan "(Lewat deadline)" hanya karena deadline sudah lewat. Form tugas baru kini memakai default pengingat dari Profil (10 menit pada akun demo).
- **Kendala:** Emulator sempat mati di tengah sesi sehingga uji dilanjutkan setelah boot ulang; data tidak hilang karena bersumber dari Firestore. `flutter analyze` dan `flutter build apk --debug` lulus.
- **Rencana Besok:** Finalisasi: format, hapus sisa kode mati, lengkapi dokumentasi, build APK release, tag `v1.0`, dan siapkan demo.
