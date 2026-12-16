# Log Vibe Coding & Kolaborasi AI: Kandang Telur

Pencatatan prompt penting, output AI, dan revisi mandiri sesuai ketentuan PRD Bagian 12 & 13.

---

## Orang A — Akun, Task, dan Kandang

### Sesi 1: Setup Firebase, Kerangka Project, dan Autentikasi (Hari 1)

**Prompt:** "Baca PRD, cek kondisi project, dan perkirakan saya ada di langkah mana. Lalu rapikan jadi setup awal saja supaya rekan tim bisa mulai mengerjakan bagiannya masing-masing, pastikan `flutter run` jalan tanpa error."

**Hasil:** Pemeriksaan menemukan konfigurasi Firebase sudah terpasang tetapi SHA-1 belum terdaftar, dan beberapa fitur milik anggota lain sudah terlanjur dibuat. Kode dipangkas menjadi kerangka berisi inisialisasi Firebase, model, autentikasi, dan shell tiga tab kosong. `AuthService` diperbaiki agar memanggil `GoogleSignIn.initialize(serverClientId: ...)` sebelum `authenticate()`, sesuai API v7.

**Revisi manual:**
- Memutuskan menghapus seluruh fitur yang sudah terlanjur dibuat, **termasuk bagian saya sendiri**, agar setiap anggota benar-benar menulis fiturnya sendiri sesuai PRD Bagian 2 dan 11. Login dan Daftar sengaja dipertahankan karena tanpa itu rekan tim tidak bisa masuk untuk menguji pekerjaannya.
- Menolak langkah wizard Firebase Console yang menyuruh menambahkan `firebase-bom` ke `build.gradle.kts`. Instruksi itu untuk Android native; di Flutter versi SDK diatur oleh package di `pubspec.yaml` dan penambahan manual justru menimbulkan bentrok versi.
- Mendiagnosis sendiri penyebab pendaftaran akun yang menggantung. Dugaan awal (nama database bukan `(default)`) terbantah setelah dicek di console, lalu Rules Playground menunjukkan rules masih `allow read, write: if false`. Diganti dengan aturan per pengguna dari PRD Bagian 9 dan diverifikasi ulang lewat pendaftaran akun nyata.

### Sesi 2: TaskService dan TaskProvider (Hari 2)

**Prompt:** "Kerjakan todo hari ini bagian saya."

**Hasil:** `TaskService` dengan satu stream `users/{uid}/tasks` terurut `createdAt` dan CRUD, serta `TaskProvider` dengan `tasks`, `loading`, `error`, `listenToTasks`, `stopListening`, CRUD, dan `generateNotifId`. Provider dihubungkan ke `MultiProvider` dan siklus hidup stream mengikuti status login di `SplashGate`.

**Revisi manual:**
- `uid` disimpan di dalam provider, tidak dioper pada setiap pemanggilan, supaya B dan C cukup memanggil `addTask(task)` tanpa perlu tahu uid. Pemanggilan sebelum `listenToTasks` melempar `StateError` yang jelas, bukan menulis ke lokasi yang salah.
- **Tidak** menambahkan `addSubtask`, `toggleSubtask`, dan `hatch` meskipun mudah dikerjakan sekalian, karena PRD Bagian 11 menugaskannya ke Orang B lewat PR terpisah.
- Belum memanggil penjadwalan notifikasi, karena `schedule(task)`/`cancel(task)` milik Orang C baru dijadwalkan hari 3.
- Mengembalikan perubahan `dart format` pada lima file yang tidak tersentuh pekerjaan ini, agar diff tetap bersih dan permukaan konflik tidak melebar.

### Sesi 3: Review dan Perbaikan Titik Pertemuan Subtask (Hari 2)

**Prompt:** "Review PR dari Orang B, lalu pull ke branch saya dan perbaiki temuannya."

**Hasil:** Review menemukan enam hal: `hatchTask` tanpa pengaman telur yang sudah menetas, `id` subtask tanpa jaminan unik, batas 10 subtask yang gagal tanpa pesan, validasi judul subtask yang belum ada, empat method yang `return` diam-diam saat telur tidak ditemukan, dan risiko lost update dari penulisan ulang seluruh array `subtasks`.

**Revisi manual:**
- Mengubah tanda tangan `addSubtask(taskId, Subtask)` menjadi `addSubtask(taskId, String title)` supaya `id` digenerate di dalam provider. Pemilik data yang menjaga keunikan id, bukan pemanggil — alternatifnya (menerima `Subtask` lalu mengabaikan `id`-nya) menyesatkan pembaca kode.
- Batas 10 subtask dan validasi judul 1-60 karakter sekarang melempar `StateError` berbahasa Indonesia, bukan `return` kosong, agar UI bisa menampilkannya sesuai PRD Bagian 7.
- `hatchTask` memilih `return` diam-diam, bukan melempar, saat telur sudah menetas. Animasi menetas berjalan ~2 detik (Bagian 6.7) sehingga tekan ganda itu wajar; menetaskan harus idempoten, bukan memunculkan error ke peternak.
- Menolak memperbaiki risiko lost update. Penulisan ulang seluruh array sudah sesuai Bagian 9 ("satu penulisan menyimpan semuanya"), dan transaksi Firestore hanya menambah kerumitan untuk app satu pengguna satu perangkat.
- Tidak menyentuh `hatchTask` untuk pembatalan notifikasi, karena `cancel()` milik Orang C baru dijadwalkan hari 3.

### Sesi 4: Kandang dan Form Telur (Hari 3)

**Prompt:** "Kerjakan progress hari ini." Lalu: "Update agar progress code seluruhnya selesai 2 hari dari sekarang, dan kerjakan bagian saya untuk hari ini versi lebih barunya."

**Hasil:** Milestone Bagian 14 dipadatkan lagi menjadi kode beku di akhir hari 5, dengan hari 6 untuk integrasi dan hari 7 untuk finalisasi. Lalu `coopTasks`, getter label di model `Task`, `TaskCard`, `KandangScreen`, Form Telur, geser-hapus berkonfirmasi, dan penyambungan `schedule`/`cancel`.

**Revisi manual:**
- Menolak `Timer.periodic` satu detik untuk lama mengeram. Satuan terkecil Bagian 7 adalah menit, jadi satu detik berarti 29 rebuild sia-sia per perubahan yang terlihat. Dipakai 30 detik, dan ticker itu sekalian membuat telur berubah busuk sendiri saat deadline terlewat.
- Mengurutkan di provider, bukan di layar, karena "Urutan Kandang" adalah aturan bisnis Bagian 7. Stream Firestore tetap `orderBy('createdAt')` supaya pengurutan `dueAt` + `priority` tidak menuntut indeks komposit.
- Membuka `newSubtaskId()` di provider. Form Telur harus membuat `Subtask` sebelum dokumen telurnya ada, dan membiarkan form membuat id sendiri berarti ada dua skema id yang bisa melenceng.
- Membungkus `schedule()` dengan `try/catch`. Tanpa itu, menyimpan telur di Chrome akan tampak gagal padahal datanya sudah masuk Firestore.
- Memecah Form Telur saat sudah 343 baris, bukan membiarkannya. Pemecahannya per widget field, bukan per lapisan, supaya tidak jadi abstraksi berlebihan yang dilarang Bagian 12.
- Membiarkan `task_form_screen.dart` di 240 baris dan tidak memecahnya lagi. Memisahkan logika simpan dan penjadwalan dari layarnya hanya akan memindahkan kerumitan, bukan mengurangi.
- Memilih tidak mengubah stream menjadi dua langganan terpisah untuk telur mengeram dan telur busuk. Status telur dihitung, tidak disimpan (Bagian 9), jadi pemisahannya memang pekerjaan sisi klien.

### Sesi 5: Ringkasan Harian dan Tugas Terlewat (Hari 4)

**Prompt:** "Lanjutkan progress hari ini untuk orang A."

**Hasil:** Getter `activeTasks`, `overdueTasks`, `completedTodayTasks`, `lateCompletedToday` di provider; widget `TodaySummary`; tab Tugas dengan dua bagian terpisah; pengamat daur hidup aplikasi; pesan penyimpanan tiga keadaan.

**Revisi manual:**
- Memilih `CircularProgressIndicator` di dalam `Stack` ketimbang menulis `CustomPainter` untuk cincin progresnya. Hasil visualnya sama, dan Bagian 12 melarang menulis ulang apa yang sudah disediakan Flutter.
- Membatasi ilustrasi anak ayam pada 8 gambar lalu "+{n}". Tanpa batas, pengguna yang menyelesaikan 20 tugas akan merusak tata letak kartunya.
- Memakai ikon berbeda untuk tugas yang selesai terlambat, memanfaatkan `isLateHatch` yang sudah ada, supaya informasinya tidak hilang hanya karena copy-nya diseragamkan.
- Menolak menyimpan hitungan "selesai hari ini" sebagai field di Firestore. Bagian 9 menegaskan status dihitung, tidak disimpan, dan menyimpannya berarti harus ada pekerjaan yang membersihkannya setiap tengah malam.
- Menambahkan `didChangeAppLifecycleState` walaupun ticker 30 detik sudah menangkap pergantian hari. Bagian 7 meminta hitungan diperbarui saat app kembali aktif, dan menunggu sampai 30 detik dengan angka basi di layar bukan perilaku yang benar.
- Menurunkan `activeTasks` dan `overdueTasks` dari `coopTasks` yang sudah ada, bukan mengurutkan dua kali. Satu tempat untuk aturan urutan Bagian 7.
- Menambahkan keadaan ketiga pada pesan penyimpanan. Sebelumnya, menyimpan tugas dengan deadline yang sudah lewat memunculkan pesan "hanya notifikasi deadline yang dijadwalkan", padahal kenyataannya tidak ada notifikasi apa pun yang terjadwal.

### Sesi 6: Perapian Sebelum Kode Dibekukan (Hari 5)

**Prompt:** "Kerjakan progress hari ini."

**Hasil:** Pemecahan `coop_screen.dart`, pengangkatan `EmptyState`, `SectionHeader`, dan `OfflineBanner` menjadi widget sendiri, pembuangan parameter mati dan `debugPrint`, warna prioritas yang mengikuti tema, serta banner offline.

**Revisi manual:**
- Memilih `snapshot.metadata.isFromCache` ketimbang menambah package deteksi konektivitas. Firestore sudah memberi tahu apakah data berasal dari cache, dan menambah dependensi baru di hari terakhir ngoding adalah risiko yang tidak perlu.
- Menunda pergantian status offline 4 detik setelah menemukan `isFromCache` bernilai benar sesaat pada setiap pembukaan app yang normal. Tanpa penundaan, banner berkelip setiap kali app dibuka dan pengguna akan belajar mengabaikannya.
- Menyembunyikan kartu ringkasan saat benar-benar kosong, bukan menambah teks baru. Masalahnya bukan kurang penjelasan melainkan tiga penjelasan untuk satu keadaan.
- **Menolak memecah `login_screen.dart`** yang 285 baris walau melewati batas Bagian 12. Layar itu satu-satunya jalur yang sudah terbukti jalan di HP asli termasuk login Google, dan memecahnya di hari terakhir ngoding tanpa perangkat untuk menguji ulang berarti menukar risiko nyata dengan kepatuhan gaya. Diusulkan masuk slot "rapikan kode" hari 7, saat HP bisa dipakai memverifikasi ulang tepat setelahnya.
- **Tidak menyentuh `profile_screen.dart` dan README** walaupun keduanya menahan Kriteria Selesai. Keduanya jatah Orang B dan C hari ini; mengambilnya di hari terakhir akan bentrok dengan pekerjaan mereka dan merusak pembagian Bagian 11.
- Memindahkan `OfflineBanner` ke filenya sendiri setelah `kandang_screen.dart` kembali melewati 200 baris. Batas Bagian 12 dipakai sebagai pemicu memecah, bukan sebagai angka yang dikira-kira.

---

## Log Anggota B

### Sesi 1: Setup Lingkungan, Model Subtask, SHA-1, & Aset Visual Telur (Hari 1)
- **Prompt:**
  > "Jalankan git checkout, git pull, flutter pub get, dan keytool untuk menampilkan kode SHA-1 dari debug.keystore. Baca PRD lalu jelaskan pembagian tugas dan milestone Orang B. Buat komponen aset visual telur (EggWidget) di lib/widgets/egg_widget.dart yang mencakup tahap telur utuh, retak tahap 1-3, busuk, dan anak ayam menetas."
- **Hasil AI:**
  - Dependensi terpasang dan kode SHA-1 diperoleh.
  - Komponen `EggWidget` dibuat dengan `CustomPainter` dan gradien warna telur untuk merender tahapan retakan dan visual ayam tanpa memerlukan file PNG eksternal.
  - Perbaikan inisialisasi Firebase dan `MultiProvider` di `main.dart` agar rute navigasi aplikasi berjalan tanpa exception.
- **Revisi Mandiri:**
  - Menyesuaikan proporsi ukuran dinamis (`size`) pada `EggWidget` agar konsisten saat digunakan di kartu maupun layar detail.
  - Memastikan model `Subtask` di `lib/models/subtask.dart` selaras dengan kebutuhan detail telur dan aturan bisnis PRD.

### Sesi 2: Titik Temu TaskProvider & Manajemen Subtask (Hari 2)
- **Prompt:**
  > "Lakukan git pull origin main sesuai arahan Orang A, lalu lengkapi titik temu Orang B pada TaskProvider dengan method addSubtask, toggleSubtask, deleteSubtask, dan hatchTask sesuai PRD Bagian 11."
- **Hasil AI:**
  - `git pull origin main` berhasil menggabungkan perubahan `TaskProvider` dari Orang A dan `NotificationService` dari Orang C tanpa konflik.
  - Method `addSubtask`, `toggleSubtask`, `deleteSubtask`, dan `hatchTask` berhasil ditambahkan ke `lib/providers/task_provider.dart`.
- **Revisi Mandiri:**
  - Memastikan validasi batas maksimal 10 subtask terjaga di level provider (`task.subtasks.length >= 10`).
  - Memverifikasi bahwa setiap perubahan subtask dan penetasan telur langsung memicu `updateTask()` ke Firestore.

### Sesi 3: Layar Detail Telur & Interaktivitas Subtask (Hari 3)
- **Prompt:**
  > "Lakukan git pull origin main dari pembaruan PRD 7 hari Orang A, lalu bangun DetailScreen utuh di lib/screens/detail_screen.dart dengan EggWidget besar, list subtask ber-checkbox, input tambah subtask, hapus subtask, dan bar progres retakan, serta hubungkan dengan TaskProvider."
- **Hasil AI:**
  - `DetailScreen` terhubung secara reaktif dengan `TaskProvider` (`tasks.firstWhere`), menampilkan visual `EggWidget` besar (130px), rincian status & waktu, progress bar dinamis, dan pengelolaan subtask interaktif.
  - Tautan navigasi kartu di `coop_screen.dart` diperbarui ke `_openDetail(task)`.
- **Revisi Mandiri:**
  - Menghapus import tak terpakai dan menyesuaikan pemanggilan `addSubtask(task.id, text)` agar serasi dengan skema id unik otomatis dari `TaskProvider`.
  - Memastikan `dart analyze lib` lulus 100% tanpa ada warning maupun error.

### Sesi 4: Penyelesaian Tugas, Animasi Selesai, & Penyelarasan Bahasa (Hari 4)
- **Prompt:**
  > "Lakukan git pull origin main, selaraskan seluruh teks antarmuka di DetailScreen dan HatchAnimationDialog sesuai aturan bahasa to-do list biasa pada PRD Bagian 1, implementasikan tombol Selesaikan dengan dialog konfirmasi dan pembatalan notifikasi, serta mode hanya-baca untuk tugas yang sudah selesai."
- **Hasil AI:**
  - Copywriting diubah sepenuhnya ke bahasa to-do list: "Selesaikan", "Lama dikerjakan", "Selesai terlambat", "Terlewat", dan "Kembali ke Tugas" tanpa ada kata bertema peternakan di teks UI.
  - Tombol "Selesaikan" kini memanggil `NotificationService.instance.cancel(task)` dan `TaskProvider.hatchTask(task.id)`, diikuti overlay animasi `HatchAnimationDialog`.
  - Mode hanya-baca (*read-only*) aktif saat `task.isHatched`: input subtask, tombol edit di AppBar, tombol hapus subtask, dan tombol selesaikan otomatis disembunyikan/dinonaktifkan.
- **Revisi Mandiri:**
  - Menambahkan ticker periodic 30 detik untuk memperbarui durasi pengeraman dan sisa deadline secara berkala tanpa rebuild berlebih.
  - Memverifikasi bahwa seluruh kode lolos `dart analyze lib` tanpa error maupun warning.

### Sesi 5: Layar Profil Utuh, Mode Gelap, & Default Pengingat (Hari 5 - Code Freeze)
- **Prompt:**
  > "Lakukan git pull origin main, selesaikan milestone Hari 5 untuk Orang B: bangun layar Profil lengkap dengan info akun, toggle Dark Mode, dropdown default pengingat terhubung Firestore melalui SettingsProvider, status notifikasi, konfirmasi logout, dan pastikan code freeze siap tanpa error."
- **Hasil AI:**
  - `SettingsProvider` diimplementasikan dengan listener `authStateChanges()`, membaca dan menyimpan pengaturan (`darkMode`, `defaultReminderMinutes`) ke dokumen Firestore `users/{uid}`.
  - `ProfileScreen` dirombak total dari placeholder menjadi UI profil yang rapi dengan `CircleAvatar`, nama, email, SwitchListTile Mode Gelap, dropdown Default Pengingat, info notifikasi, dan tombol dialog konfirmasi sign out.
  - `main.dart` diperbarui dengan `Consumer<SettingsProvider>` untuk menyetel `themeMode` secara reaktif dan mendukung tema terang & gelap berbasis Material 3 dengan seed orange.
- **Revisi Mandiri:**
  - Memastikan `MultiProvider` tetap membungkus `MaterialApp` sehingga `SettingsProvider`, `AuthProvider`, dan `TaskProvider` dapat diakses dari seluruh rute navigasi tanpa `ProviderNotFoundException`.
  - Mengatur nilai default `defaultReminderMinutes` sebesar 10 menit sesuai PRD jika data belum tersimpan di Firestore.
  - Memverifikasi hasil kode dengan `dart analyze lib` (0 issues found) dan merapikan format kode dengan `dart format`.

### Sesi 6: Redesign Ergon Design System v2.1 (Detail & Profil)
- **Prompt:**
  > "Pull dari main, baca PRD terbaru tentang Ergon Design System v2.1, lalu implementasikan redesign sesuai scope Orang B."
- **Hasil AI:**
  - `DetailScreen` diperbarui memakai `ErgonColors.of(context)`, `ErgonTheme.tabular` untuk durasi & jumlah subtask, kartu metadata berbingkai 1px, progress bar rounded, dan tile subtask modern.
  - `ProfileScreen` diperbarui memakai kartu profil dengan `ErgonCornerTrim`, avatar inisial, kartu pengaturan berkelompok dengan pembatas hairline, dropdown pengingat, badge status notifikasi aktif, dan tombol keluar bergaya `dangerSoft`.
- **Revisi Mandiri:**
  - Memastikan tidak menduplikasi aset flat 2D (`EggWidget`, `HatchAnimationDialog`, `ErgonCornerTrim`) yang sudah ter-merge di `main` agar tidak memicu konflik.
  - Memverifikasi hasil akhir dengan `dart format` dan `flutter analyze lib` (0 error, 0 warning).

---

## Orang C — Notifikasi dan History

### Hari 1 — 16 November 2026

**Prompt:** Buat `NotificationService` untuk inisialisasi `flutter_local_notifications`, timezone perangkat, channel "Pengingat Telur", permintaan izin Android 13, dan notifikasi tes. Tambahkan tombol tes sementara di tab History.

**Hasil:** Service, ikon notifikasi Android, inisialisasi di `main.dart`, dan tombol tes di History.

**Revisi manual:** Menyesuaikan API `flutter_local_notifications` 22.3.3 yang memakai named parameter, memilih drawable `ic_notification`, dan memisahkan permintaan izin dari penjadwalan. Menambahkan fallback `Etc/GMT` karena emulator mengembalikan nama zona waktu `GMT` yang tidak ada di database `timezone`.

### Sesi 2: Penjadwalan dan Pembatalan Notifikasi (Hari 2)

**Prompt:** Setelah `git pull origin main`, lanjutkan milestone Hari 2: implementasikan `schedule(Task)` dan `cancel(Task)` dengan pengingat H-menit dan deadline, lalu buktikan notifikasi muncul 1 menit kemudian di emulator.

**Hasil:** `schedule(Task)` membatalkan notifikasi lama lalu menjadwalkan pengingat pada `notifId` dan deadline pada `notifId + 1`, hanya untuk waktu yang masih di masa depan. `cancel(Task)` menghapus pengingat, deadline, dan slot tunda, sedangkan `cancelAll()` disiapkan untuk logout. Tombol uji sementara di History menjadwalkan pengingat 1 menit dan deadline 2 menit. Keduanya muncul saat app di background dengan teks sesuai PRD, dan tombol batal menghapus notifikasi serta alarmnya.

**Revisi manual:**
- Memilih `exactAllowWhileIdle` bila `canScheduleExactNotifications()` mengizinkan, lalu jatuh ke `inexactAllowWhileIdle` bila izin alarm belum ada atau sempat dicabut. Ini mengikuti PRD Bagian 8.3 agar pengingat tetap berjalan meski bisa terlambat beberapa menit.
- Melewati pengingat yang waktunya sudah lewat, bukan menjadwalkannya ke masa lalu. `reminderAt` dan `isReminderMissed` disiapkan agar form bisa menampilkan peringatan sesuai PRD Bagian 7.
- Memakai `tz.TZDateTime.from(at, tz.local)` supaya waktu dari Firestore tetap mengikuti zona waktu perangkat setelah zaman waktu diinisialisasi.
- Belum memanggil `schedule` dan `cancel` dari `TaskProvider` karena integrasi tersebut dijadwalkan Hari 3. Tombol uji di History bersifat sementara.

### Sesi 3: Jadwal Ulang Notifikasi Saat App Dibuka (Hari 3)

**Prompt:** Setelah `git pull origin main`, lanjutkan milestone Hari 3: lengkapi penjadwalan notifikasi yang belum terpasang dan buktikan di emulator.

**Hasil:** `NotificationService.rescheduleAll()` membatalkan alarm pending lalu menjadwalkan ulang semua telur. `TaskService.getTasks()` mengambil data sekali dari Firestore, dan `TaskProvider.listenToTasks()` memanggil sinkronisasi itu sekali per sesi. Form Telur dari Orang A ternyata sudah memanggil `schedule()` dan `cancel()` saat simpan/hapus, jadi bagian itu tidak diduplikasi. Pengujian memakai task "UjiResync" dengan pengingat 5 menit: alarm 13:06 dan 13:11 aktif, `force-stop` menghapus proses dan alarm, lalu launch ulang memunculkan kembali kedua alarm yang sama tanpa duplikasi.

**Revisi manual:**
- Mengambil data lewat `getTasks()` sekali, bukan menunggu snapshot stream pertama. Snapshot pertama bisa berasal dari cache dan belum tentu sudah memuat perubahan terbaru; pembacaan sekali setelah login lebih jelas untuk kebutuhan "app dibuka".
- Memanggil `cancelAllPendingNotifications()` sebelum menjadwalkan ulang agar alarm milik telur yang sudah dihapus di perangkat lain tidak tertinggal. Notifikasi yang sudah tampil tidak ikut dihapus massal.
- Membungkus penjadwalan per telur dengan `try/catch` agar satu data rusak tidak menggagalkan seluruh proses, dan mengecek `_uid` setelah pembacaan agar hasil pengguna lama tidak dijadwalkan setelah logout.
- Tidak menambahkan `schedule()` ke `updateTask()` karena method itu juga dipakai saat centang subtask. Penjadwalan tetap dilakukan di Form Telur, dan sinkronisasi massal hanya saat app dibuka.
- `main` saat itu tidak bisa dianalisis penuh karena `DetailScreen` milik Orang B mengimpor `hatch_animation.dart` yang belum ada. Untuk build dan uji dipakai stub lokal yang tidak di-commit, lalu dihapus.

### Sesi 4: Pembatalan Notifikasi dan Riwayat Dasar (Hari 4)

**Prompt:** Setelah `git pull origin main`, lanjutkan milestone Hari 4 bagian C: batalkan notifikasi saat tugas menetas dan dihapus, lalu bangun Riwayat dasar beserta filter dan label terlambat.

**Hasil:** `TaskProvider.hatchTask()` dan `deleteTask()` sekarang membatalkan notifikasi setelah perubahan Firestore berhasil, sehingga semua pemanggil mendapat perilaku yang sama. Layar `HistoryScreen` diganti menjadi daftar tugas selesai yang dikelompokkan per tanggal, menampilkan jam selesai, lama pengerjaan, dan label "Terlambat", dengan filter Semua / 7 hari / Bulan ini. Tap item membuka `DetailScreen` hanya-baca. Tombol uji notifikasi dan method `showTestNotification()` dihapus, dan teks notifikasi disesuaikan dengan PRD 8.1.

**Revisi manual:**
- Menaruh pembatalan di provider, bukan di layar, karena Detail dan Riwayat juga bisa menjadi jalur penghapusan/penyelesaian di masa depan. Pemanggilan `cancel()` lama di `KandangScreen` dihapus agar tidak ganda.
- Memilih filter 7 hari dari awal hari enam hari lalu, bukan 168 jam berjalan, supaya "7 hari" berarti tujuh tanggal kalender termasuk hari ini.
- Mengurutkan dan mengelompokkan di layar dari satu `List<Task>` provider, tanpa query Firestore tambahan. Data tugas kecil dan stream sudah menyediakan semua yang dibutuhkan.
- Menampilkan empty state berbeda saat filter kosong tetapi riwayat keseluruhan ada, agar pengguna tahu datanya tidak hilang.
- Menguji dengan data Firestore REST berisi tanggal hari ini, 3 hari lalu, 10 hari lalu, dan bulan lalu. Hasil filter 7 hari (3 item), Bulan ini (4 item), dan Semua (5 item) sesuai; data uji lalu dihapus.
- Membuktikan pembatalan lewat `dumpsys alarm`: 4 alarm untuk dua tugas aktif, menjadi 2 setelah satu tugas menetas, lalu 0 setelah tugas kedua dihapus. Relaunch tidak memunculkan alarm untuk tugas yang sudah selesai atau terhapus.

### Sesi 5: Streak, Rekor, dan README (Hari 5)

**Prompt:** Setelah `git pull origin main`, lanjutkan milestone Hari 5 bagian C: tuntaskan Riwayat dengan streak dan rekor, lalu isi README dengan cara pakai dan screenshot.

**Hasil:** `HistoryStats` menambahkan streak harian, rekor tercepat, dan rekor terlama di atas daftar Riwayat. `HistoryScreen` memakai `EmptyState` dan `SectionHeader` yang sama dengan layar lain, serta menyembunyikan statistik/filter saat belum ada riwayat. README diisi deskripsi aplikasi, fitur, akun demo, cara pakai, cara menjalankan, struktur folder, dan tautan dokumentasi. Tiga screenshot diambil dari emulator: Tugas, Detail, dan Riwayat.

**Revisi manual:**
- Streak dihitung dari tanggal kalender lokal. Bila hari ini belum punya tugas selesai, hitungan dimulai dari kemarin sesuai PRD Bagian 7, supaya streak tidak langsung putus sebelum hari selesai.
- Rekor dihitung dari seluruh tugas selesai, bukan dari hasil filter, karena rekor bersifat keseluruhan. Nilainya memakai `Task.incubationDuration` yang sudah dipakai di Detail.
- Statistik dan filter tidak ditampilkan saat riwayat kosong agar layar kosong tetap sederhana. Saat filter aktif tidak menemukan data, pesan empty state berbeda agar pengguna tahu datanya masih ada.
- Screenshot memakai akun demo terpisah berisi sembilan tugas contoh. Data screenshot di akun tes dihapus, tetapi tugas lama milik akun tes tidak disentuh.
- Filter diverifikasi dengan data contoh: 7 hari = 4 tugas, Bulan ini = 5, Semua = 6. Detail dari Riwayat tidak menampilkan tombol edit atau selesaikan.
- Ditemukan Detail tugas selesai masih menampilkan "(Lewat deadline)" untuk deadline yang sudah lewat meski selesai tepat waktu. Layar itu milik Orang B, jadi dicatat untuk uji silang Hari 6.
- Grafik 7 hari dan tombol Tunda 10 menit tidak dikerjakan karena sudah dipotong dari rencana pemadatan. `flutter analyze` dan build APK debug tetap lulus.

### Sesi 6: Integrasi dan Bug Bash (Hari 6)

**Prompt:** "lanjutkan progres untuk hari ke 6. jangan lupa pull origin main ya"

**Hasil:** `origin/main` ditarik setelah PR #18 ter-merge, lalu branch `c/finalisasi-day6` dibuat. Uji end-to-end di emulator Android API 37 membuktikan notifikasi deadline dan pengingat H-5 muncul tepat waktu saat app di background, izin `POST_NOTIFICATIONS` diminta di Android 13+, alarm tepat waktu dipakai, dan penjadwalan ulang setelah force-stop menghasilkan empat alarm untuk tiga tugas tanpa duplikasi. Pembatalan notifikasi terverifikasi saat tugas diselesaikan, dihapus, dan saat logout. Uji dua akun menunjukkan data dan alarm tidak bocor antar akun. Dua bug lintas tim diperbaiki: label "(Lewat deadline)" pada Detail tugas selesai dan default pengingat Profil yang belum dipakai Form Tugas.

**Revisi manual:**
- Memperbaiki label deadline di `DetailScreen` saja, bukan mengubah `Task.remainingLabel`. History memakai `isLateHatch` dan tidak menampilkan sisa waktu, jadi perubahan model akan memperluas dampak tanpa manfaat.
- Memakai dokumen Firestore REST untuk membuat tugas uji dengan deadline presisi, lalu force-stop dan relaunch. Cara ini menguji jalur `rescheduleAll()` yang sebenarnya tanpa menghabiskan waktu di pemilih tanggal, dan data uji bisa dihapus tepat setelah selesai.
- Memasang ulang APK agar izin notifikasi kembali belum diberikan, sehingga dialog izin runtime Android 13+ benar-benar teruji. Setelah izin diberikan, alarm tepat waktu tercatat dengan `exactAllowReason=policy_permission`.
- Menghubungkan `defaultReminderMinutes` dari `SettingsProvider` ke nilai awal Form Tugas. Sebelumnya dropdown Profil tersimpan tetapi tidak pernah memengaruhi form, sehingga fitur default pengingat hanya terlihat aktif.
- Tidak mengubah status "Pengingat dan deadline aktif" di Profil menjadi pengecekan izin langsung. Itu kosmetik, bukan Kriteria Selesai, dan menambah pembacaan izin asinkron di hari bug bash.
- Sempat gagal menghapus dua dokumen uji karena URL REST dibangun dari id saja; penghapusan diulang memakai `name` lengkap dari respons daftar. Data demo diverifikasi kembali berisi sembilan tugas sebelum sesi ditutup.
