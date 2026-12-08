# PRD & Milestone: Ergon (sebelumnya Kandang Telur)

Aplikasi to-do list Flutter. Tim 3 orang, durasi 7 hari.

## 1. Ringkasan

Aplikasi to-do list biasa: buat tugas, pecah jadi subtask, pasang deadline dan pengingat, tandai selesai, lihat riwayat.

Yang membedakannya hanya **ilustrasinya**. Progres subtask digambarkan sebagai telur yang makin retak, dan tugas yang selesai digambarkan sebagai anak ayam. Gambar itu murni visual, sebagai hadiah kecil yang membuat menyelesaikan tugas terasa menyenangkan.

### Aturan bahasa antarmuka

**Seluruh teks yang dibaca pengguna memakai bahasa to-do list biasa.** Tidak ada kata telur, kandang, ayam, menetas, mengeram, atau busuk di antarmuka. Metafora peternakan hidup di gambar, bukan di kata.

| Konsep | Copy di antarmuka | Nama di kode dan Firestore |
| --- | --- | --- |
| Tugas | "Tugas" | `Task`, `tasks` |
| Judul tugas | "Judul tugas" | `title` |
| Subtask | "Subtask" | `Subtask`, `subtasks` |
| Tandai selesai | "Selesaikan" | `hatchTask`, `hatchedAt` |
| Sudah selesai | "Selesai" | `isHatched` |
| Selesai setelah deadline | "Selesai terlambat" | `isLateHatch` |
| Lewat deadline, belum selesai | "Terlewat" | `isRotten` |
| Lama pengerjaan | "Lama dikerjakan" | `incubationDuration` |
| Jumlah selesai hari ini | "Selesai hari ini" | - |
| Tab 1 | "Tugas" | `CoopScreen`, `KandangScreen` |
| Tab 2 | "Riwayat" | `HistoryScreen` |
| Tab 3 | "Profil" | `ProfileScreen` |

**Nama di kolom kanan tidak diubah.** `hatchedAt` dan `notifId` adalah nama field di Firestore: menggantinya berarti memigrasi data yang sudah ada dan menyentuh file ketiga anggota sekaligus, beberapa hari sebelum kode dibekukan. Nama internal yang bertema bukan masalah karena tidak pernah dibaca pengguna. Bagian 7 dan Bagian 9 karena itu tetap memakai istilah lamanya.

Nama aplikasi yang tampil ke pengguna telah diputuskan menjadi **Ergon** (menggantikan nama sementara "Kandang Telur"). Seluruh panduan warna, tipografi, komponen UI, ikon flat 2D, aset telur & anak ayam modern, serta hiasan grafis *geometric shapes* oranye–kuning terdokumentasi di `docs/design-system.html` (buka langsung di browser untuk pratinjau interaktif Light/Dark Mode dan simulasi animasi selesai).

## 2. Tujuan

- Aplikasi jadi dan berjalan di Android dalam 2 minggu.
- Semua anggota menulis kode di fitur utuh miliknya sendiri (UI + logika + data).
- Proses terdokumentasi lewat commit, PR, dan log harian.

## 3. Ruang Lingkup Fitur

### Wajib (dari tugas)

1. **Reminder to-do:** notifikasi pada waktu deadline.
2. **Notif H-sekian menit:** pengguna memilih berapa menit sebelum deadline (5, 10, 30, 60).
3. **Subtask:** tiap tugas punya daftar subtask dengan bar progres.

### Fitur bertema (ilustrasi)

4. Halaman **Tugas** (tugas berjalan + ringkasan selesai hari ini dengan ilustrasi anak ayam).
5. **Selesaikan** dengan animasi dan pencatatan lama pengerjaan.
6. **Riwayat** semua tugas yang pernah selesai (judul, tanggal, lama dikerjakan).
7. Penanda **terlewat** untuk tugas yang lewat deadline.

### Akun dan data

8. **Login** dengan Google atau email, termasuk daftar dan lupa password.
9. **Firestore:** data tiap akun tersimpan di cloud, tersinkron antar perangkat, dan tetap bisa dipakai tanpa internet.

### Tambahan

10. Prioritas (kecil, sedang, besar).
11. Snooze dari notifikasi.
12. Rekor (tugas tercepat dan paling lama dikerjakan) dan streak harian.
13. Dark mode.
14. **Highlight:** grafik statistik tugas selesai per hari (fl\_chart).

Jika waktu mepet, korbankan urutan paling bawah: 14, lalu 13, lalu 12.

## 4. Halaman dan Navigasi

&#91;embedded content: peta halaman · 9 layar, 3 tab\]

Pengguna yang belum login hanya melihat Login dan Daftar. Setelah masuk, tiga tab (Tugas, Riwayat, Profil) selalu tersedia. Form Tugas dan Detail Tugas dibuka dari tab Tugas, Detail juga dari Riwayat (hanya-baca), dan Animasi Selesai muncul setelah tombol Selesaikan.

## 5. Alur Pengguna

&#91;embedded content: alur utama · dari buka app sampai masuk History, 2 percabangan\]

Tugas selalu bisa diselesaikan. Bila deadline terlewat, tugas ditandai terlewat dan hasilnya "selesai terlambat", tetap masuk Riwayat dan tetap menambah hitungan selesai hari itu. Subtask yang dicentang membuat ilustrasi telurnya makin retak.

## 6. Spesifikasi Halaman

Sembilan layar. Navigasi bawah punya tiga tab: Tugas, Riwayat, Profil.

### 6.1 Splash dan Auth Gate

- Cek status login Firebase saat app dibuka, sambil menampilkan logo aplikasi.
- Sudah login → tab Tugas. Belum → Login.

### 6.2 Login

- **Isi:** logo, kolom email, kolom password, tombol Masuk, tombol Masuk dengan Google, tautan Daftar, tautan Lupa password.
- **Aksi:** validasi lalu masuk dengan email/password atau akun Google. Lupa password mengirim email reset dari Firebase.
- **Kondisi khusus:** tombol menampilkan loading saat proses. Pesan error berbahasa Indonesia untuk email atau password salah, akun belum terdaftar, dan tidak ada internet.

### 6.3 Daftar

- **Isi:** nama panggilan, email, password (minimal 6 karakter), konfirmasi password.
- **Aksi:** membuat akun, menyimpan nama panggilan, membuat dokumen `users/{uid}`, lalu masuk ke tab Tugas.
- **Kondisi khusus:** pesan error bila email sudah dipakai atau konfirmasi password tidak sama.

### 6.4 Tugas (tab 1)

- **Isi:** sapaan "Halo, {nama}"; kartu ringkasan harian (lihat di bawah); daftar tugas berjalan diurutkan dari deadline terdekat (tanpa deadline di paling bawah); bagian terpisah "Terlewat" untuk yang lewat deadline.
- **Kartu ringkasan harian:** satu kartu berisi cincin progres dengan angka "{selesai}/{total}" di tengahnya dan label "Selesai hari ini". Di bawah cincin, barisan ilustrasi anak ayam sebanyak tugas yang selesai hari ini, maksimal 8 gambar lalu sisanya ditulis "+{n}". Baris terakhir: "{n} tugas masih berjalan". Tanpa animasi berjalan terus, supaya tidak membebani baterai.
- **Kartu tugas:** gambar telur sesuai tahap retakan sebagai ilustrasi progres, judul, sisa waktu ("2 j lagi"), chip prioritas, progres subtask ("2/5"), dan lama dikerjakan yang berjalan.
- **Aksi:** tombol "+ Tugas baru" membuka Form Tugas. Tap kartu membuka Detail. Geser kartu ke kiri untuk hapus (dengan konfirmasi).
- **Kondisi khusus:** kosong → ilustrasi dan teks "Belum ada tugas, tambah tugas pertamamu". Offline → banner kecil "Offline, data disinkronkan nanti".

### 6.5 Form Tugas (tambah dan edit)

- **Isi:** judul (wajib, maksimal 60 karakter), deadline (tanggal + jam, opsional), pengingat sebelum deadline (tidak ada, 5, 10, 30, atau 60 menit; aktif hanya bila deadline diisi), prioritas (kecil, sedang, besar; default sedang), subtask awal (maksimal 10, opsional).
- **Aksi:** Simpan membuat atau memperbarui dokumen, menjadwalkan ulang notifikasi, lalu kembali ke tab Tugas.
- **Kondisi khusus:** deadline saat membuat harus di masa depan. Bila waktu pengingat sudah lewat (misalnya deadline 20 menit lagi, pengingat 30 menit), tampilkan peringatan dan hanya notifikasi deadline yang dijadwalkan.

### 6.6 Detail Tugas

- **Isi:** ilustrasi telur besar sesuai tahap retakan, judul, tanggal dibuat, deadline, lama dikerjakan yang berjalan, status, bar progres, daftar subtask dengan checkbox, kolom tambah subtask, dan tombol besar "Selesaikan".
- **Aksi:** centang subtask memperbarui progres dan ilustrasinya. Geser subtask untuk hapus. Menu titik tiga berisi Edit dan Hapus. Tombol "Tunda 10 menit" muncul bila pengingat sudah lewat dan tugas belum selesai.
- **Selesaikan:** bila masih ada subtask belum selesai, tampil dialog konfirmasi. Setelah itu animasi selesai, lalu kembali ke tab Tugas.
- **Kondisi khusus:** tugas yang sudah selesai tampil hanya-baca dengan ringkasan lama dikerjakan.

### 6.7 Animasi Selesai

- Overlay penuh sekitar 2 detik: telur bergoyang, retak, anak ayam muncul. Murni ilustrasi, tanpa teks bertema.
- Teks "{judul} selesai! Dikerjakan {durasi}" dan tombol "Kembali".
- Tugas yang selesai setelah deadline memakai ilustrasi anak ayam lesu dan teks "selesai terlambat".

### 6.8 Riwayat (tab 2)

- **Isi:** bagian atas berisi streak dan rekor tugas tercepat serta terlama diselesaikan. Di bawahnya daftar tugas yang pernah selesai, dikelompokkan per tanggal (terbaru dulu): judul, jam selesai, lama dikerjakan, dan label "terlambat" bila perlu.
- **Aksi:** filter Semua, 7 hari, atau Bulan ini. Tap item membuka Detail hanya-baca.
- **Kondisi khusus:** kosong → "Belum ada tugas yang selesai".

### 6.9 Profil dan Pengaturan (tab 3)

- **Isi:** nama, email, saklar dark mode, pilihan default pengingat (menit), status izin notifikasi dengan tombol ke pengaturan sistem, dan tombol Keluar.
- **Aksi:** Keluar membatalkan semua notifikasi lokal, menutup sesi Firebase, dan kembali ke Login. Dark mode dan default pengingat disimpan di `users/{uid}`.

## 7. Aturan Bisnis

Semua status dihitung dari data, tidak disimpan, supaya tidak ada data yang bisa saling bertentangan.

| Topik | Aturan |
| --- | --- |
| Status Mengeram | `hatchedAt` kosong dan belum lewat `dueAt` (atau tanpa deadline) |
| Status Busuk | `hatchedAt` kosong dan waktu sekarang melewati `dueAt` |
| Status Menetas | `hatchedAt` terisi dan tidak melewati `dueAt` |
| Status Menetas terlambat | `hatchedAt` terisi dan lebih besar dari `dueAt` |
| Menetaskan | Bisa kapan saja lewat tombol Tetaskan. `hatchedAt` = saat tombol ditekan. Bila subtask belum selesai semua, tampil dialog konfirmasi |
| Tahap retakan | Tanpa subtask: utuh sampai ditetaskan. Dengan subtask: 0% utuh, 1-49% retak sedikit, 50-99% retak banyak, 100% retak penuh dan disarankan menetas (tidak otomatis) |
| Lama mengeram | `hatchedAt` dikurangi `createdAt`. Selama belum menetas: waktu sekarang dikurangi `createdAt`. Format: "45 mnt", "2 j 15 mnt", "3 h 2 j" |
| Pergantian hari | Memakai zona waktu perangkat, pukul 00:00. Dihitung ulang saat app dibuka atau kembali aktif dan saat lewat tengah malam |
| Anak ayam hari ini | Jumlah telur dengan `hatchedAt` di tanggal hari ini. Besok kembali 0, data lama tetap ada di History |
| Telur kemarin | Telur yang belum menetas tetap tampil di Kandang. Hanya hitungan anak ayam yang direset |
| Streak | Jumlah hari berturut-turut yang punya minimal 1 anak ayam. Bila hari ini belum ada, streak tetap dihitung dari kemarin |
| Rekor | Lama mengeram terpendek dan terpanjang dari semua ayam yang sudah menetas |
| Urutan Kandang | Deadline terdekat dulu. Deadline sama: prioritas lebih tinggi dulu. Tanpa deadline di paling bawah |
| Validasi judul | 1 sampai 60 karakter, tidak boleh hanya spasi |
| Validasi subtask | Maksimal 10 per telur, judul 1 sampai 60 karakter |
| Validasi deadline | Saat membuat telur harus di masa depan. Pengingat hanya bisa dipilih bila deadline diisi |
| Edit | Ubah deadline atau pengingat → notifikasi dijadwalkan ulang. Telur yang sudah menetas tidak bisa diedit |
| Hapus | Selalu dengan konfirmasi. Dokumen dihapus dan notifikasinya dibatalkan |
| Kepemilikan data | Setiap akun hanya melihat dan mengubah telurnya sendiri |

## 8. Notifikasi

Notifikasi dijadwalkan lokal di tiap perangkat dengan `flutter_local_notifications`. Firebase hanya menyimpan datanya, jadi perangkat baru harus menjadwalkan ulang dari data Firestore.

### 8.1 Jenis dan teks

| Jenis | Waktu | Judul | Isi |
| --- | --- | --- | --- |
| Pengingat H-sekian menit | `dueAt` dikurangi `reminderMinutes` | Tugas hampir jatuh tempo | "{judul}" tinggal {X} menit lagi. Ayo dikerjakan! |
| Deadline | `dueAt` | Waktunya mengerjakan | Tugas "{judul}" sudah sampai deadline. Selesaikan sekarang! |
| Tunda | Waktu sekarang + 10 menit | Tugas masih menunggu | "{judul}" belum selesai. Ditunda 10 menit. |

Tap notifikasi membuka Detail tugas yang bersangkutan.

### 8.2 Kapan dijadwalkan dan dibatalkan

| Kejadian | Tindakan |
| --- | --- |
| Tugas dibuat atau diedit | Batalkan notifikasi lama, jadwalkan pengingat dan deadline yang baru (hanya yang waktunya masih di masa depan) |
| Tugas selesai atau dihapus | Batalkan semua notifikasinya |
| App dibuka atau login di perangkat baru | Jadwalkan ulang semua tugas yang belum selesai dari data Firestore |
| Keluar (logout) | Batalkan semua notifikasi lokal |
| HP restart | Notifikasi terjadwal dipulihkan lewat boot receiver bawaan plugin (diatur di `AndroidManifest.xml`) |

Setiap tugas menyimpan `notifId`, dibuat saat tugas dibuat. Pengingat memakai `notifId`, deadline memakai `notifId + 1`, dan tunda memakai `notifId + 2`.

Karena satu tugas memakai beberapa id berurutan, `notifId` tidak boleh sekadar angka acak: dua tugas yang kebetulan mendapat angka berdekatan akan saling menimpa notifikasi, dan membatalkan tugas yang satu ikut membatalkan tugas yang lain. Aturannya:

- `notifId` selalu **kelipatan 10**, sehingga tiap tugas memiliki blok `notifId` sampai `notifId + 9` untuk dirinya sendiri.
- Nilainya dijamin belum dipakai tugas lain milik pengguna yang sama (dicek di `TaskProvider.generateNotifId`).
- Rentang `990000` ke atas dicadangkan untuk notifikasi uji coba, jadi id tugas asli selalu di bawahnya.

`hashCode` dari id dokumen tidak dipakai karena tidak dijamin sama antar-sesi.

### 8.3 Izin dan batasan Android

- **Android 13 ke atas:** izin `POST_NOTIFICATIONS` diminta saat pertama kali pengguna mengisi deadline, dengan penjelasan singkat sebelum dialog sistem muncul.
- **Android 12 ke atas:** penjadwalan tepat waktu butuh izin alarm. Bila tidak diberikan, pakai penjadwalan tidak tepat (bisa terlambat beberapa menit) dan beri tahu pengguna di Profil.
- **Channel:** satu channel "Pengingat Telur" dengan prioritas tinggi.
- **Tes wajib di HP asli**, bukan hanya emulator, mulai hari 2.
- **Tunda lewat tombol di notifikasi** dikerjakan sebagai fitur lanjutan. Cadangannya: tombol "Tunda 10 menit" di halaman Detail.

## 9. Model Data dan Firestore

Semua data satu pengguna ada di bawah `users/{uid}`, jadi aturan keamanan cukup satu: hanya pemilik yang boleh membaca dan menulis.

```
users/{uid}
  displayName, email, darkMode, defaultReminderMinutes, createdAt
users/{uid}/tasks/{taskId}
  title, createdAt, dueAt, reminderMinutes, priority, hatchedAt, notifId, subtasks[]
```

| Field di `tasks` | Tipe | Keterangan |
| --- | --- | --- |
| `title` | string | Nama telur sekaligus nama ayam |
| `createdAt` | timestamp | Awal mengeram, diisi dari jam perangkat |
| `dueAt` | timestamp atau kosong | Deadline |
| `reminderMinutes` | angka atau kosong | 5, 10, 30, atau 60 |
| `priority` | angka | 0 kecil, 1 sedang, 2 besar |
| `hatchedAt` | timestamp atau kosong | Terisi saat menetas |
| `notifId` | angka | Id dasar notifikasi lokal (lihat bagian 8) |
| `subtasks` | array of map | Tiap item: `id`, `title`, `done` |

Subtask disimpan sebagai array di dalam dokumen telur, bukan koleksi terpisah. Satu telur maksimal 10 subtask, jadi satu penulisan menyimpan semuanya dan retakan selalu konsisten dengan datanya.

Status telur tidak disimpan. Ia dihitung dari field di atas sesuai aturan bisnis (bagian 7).

**Cara membaca data:** app memuat semua telur lewat satu stream pada `tasks` yang diurutkan `createdAt`, lalu memfilter di sisi klien (Kandang, History, hari ini). Datanya kecil, jadi tidak perlu index tambahan.

**Aturan keamanan Firestore** (jangan memakai mode test yang terbuka untuk umum):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

## 10. Teknis dan Setup Firebase

- **Flutter**, state management **provider**.
- **Firebase:** `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`.
- **Notifikasi:** `flutter_local_notifications`, `timezone`, `flutter_timezone`.
- **Lainnya:** `intl` (format tanggal dan durasi), `fl_chart` (grafik).
- **Offline:** Firestore di Android menyimpan cache lokal secara bawaan, jadi telur tetap bisa dibuat dan dibaca tanpa internet, lalu disinkronkan saat online.
- **Aset & Design System:** mengacu penuh pada `docs/design-system.html` (**Ergon Design System v2.1**). Seluruh ikon UI, 7 state telur & anak ayam (`stage0`–`stage3`, `rotten`, `hatched`, `late`), *mini chick badges*, *empty states*, *brand mark*, dan 10 hiasan grafis *Bauhaus geometric shapes* (spektrum oranye `#E85D1A` hingga kuning `#FDE047`) menggunakan gaya **100% Flat 2D Vector** (tanpa ikon 3D, tanpa radial gradient glossy, dan tanpa emoji OS). Implementasi memakai `flutter_svg` atau `CustomPainter`.

### Setup Firebase (sekali, hari 1, oleh penyetel)

1. Buat project Firebase dan tambahkan dua anggota lain sebagai Editor.
2. Aktifkan Authentication dengan provider Email/Password dan Google.
3. Buat database Firestore (mode production, region Singapura) dan pasang aturan keamanan dari bagian 9.
4. Jalankan `flutterfire configure`, lalu commit hasilnya (`firebase_options.dart`, `google-services.json`) supaya anggota lain tidak mengulang. Gunakan repo private.
5. Tiap anggota mengambil SHA-1 debug laptopnya (`./gradlew signingReport` di folder `android`) dan mendaftarkannya di Firebase. Tanpa ini, login Google gagal di perangkat anggota tersebut.

### Struktur folder

```
lib/
  main.dart
  models/      task.dart, subtask.dart
  services/    auth_service.dart, task_service.dart, notification_service.dart
  providers/   auth_provider.dart, task_provider.dart, settings_provider.dart
  screens/     splash_gate.dart, login_screen.dart, register_screen.dart,
               coop_screen.dart, task_form_screen.dart, detail_screen.dart,
               history_screen.dart, profile_screen.dart
  widgets/     egg_widget.dart, task_card.dart, hatch_animation.dart
```

## 11. Pembagian Kerja (per fitur utuh)

Pembagiannya per fitur utuh, bukan per lapisan. Tiap orang menulis UI, state, dan akses data untuk fiturnya sendiri.

| Orang | Fitur milik sendiri | Layar | File utama |
| --- | --- | --- | --- |
| **A: Akun, Task, Kandang** | Login email dan Google, daftar, lupa password, AuthGate, service dan provider task, form telur, hitungan anak ayam hari ini, reset harian, telur busuk, prioritas | Splash, Login, Daftar, Kandang, Form Telur | `auth_service`, `task_service`, `task_provider`, `auth_provider`, `task_card`, layar login, daftar, kandang, form |
| **B: Subtask, Detail, Menetas, Profil** | Subtask, retakan telur, tombol Tetaskan, `hatchedAt`, animasi menetas, timer mengeram, dark mode, default pengingat, keluar | Detail Telur, Animasi Menetas, Profil | `egg_widget`, `hatch_animation`, `settings_provider`, layar detail dan profil |
| **C: Notifikasi dan History** | Penjadwalan pengingat, notif H-menit, deadline, jadwal ulang saat app dibuka, snooze, History, rekor, streak, grafik 7 hari | History (dan semua notifikasi) | `notification_service`, layar history |

**Titik pertemuan** (disepakati hari 1, supaya tidak saling menunggu):

- **A** menyediakan `TaskProvider` dengan `tasks` (stream), `addTask`, `updateTask`, `deleteTask` pada hari 2. Sebelum itu, B dan C memakai data dummy.
- **B** menambah `addSubtask`, `toggleSubtask`, dan `hatch` ke `TaskProvider` lewat PR kecil terpisah.
- **C** menyediakan `NotificationService.schedule(task)` dan `cancel(task)`. A dan B memanggilnya saat telur dibuat, diubah, dihapus, atau menetas.
- Model `Task` dan `Subtask` dibuat bersama di hari 1 dan setelah itu hanya diubah lewat kesepakatan.

## 12. Aturan Kode

- **Tanpa komentar** kecuali benar-benar perlu (misalnya workaround aneh). Nama variabel dan fungsi yang menjelaskan sendiri.
- Fungsi pendek, satu tugas. File maksimal sekitar 200 baris.
- Tanpa abstraksi berlebihan: tidak perlu repository pattern, dependency injection, atau clean architecture lengkap.
- Pakai fitur bawaan Flutter dan package populer, jangan menulis ulang yang sudah ada.
- Hapus kode mati dan print debug sebelum commit.
- Format dengan `dart format .` sebelum commit.

**Prompt dasar untuk vibe coding** (tempel di awal sesi):

> Tulis kode Flutter sesederhana dan sependek mungkin. Jangan beri komentar di kode. Jangan buat abstraksi tambahan yang tidak diminta. Pakai provider dan struktur folder berikut: ...

## 13. Bukti Proses (yang dinilai)

- **Git:** satu repo GitHub. Branch per fitur, contoh `a/kandang`, `b/subtask`, `c/notif`. Merge lewat Pull Request, minimal satu orang me-review.
- **Commit** kecil dan sering, pesan jelas (`feat: tambah form telur`, `fix: notif tidak muncul`).
- **Log harian** (file `PROGRESS.md`): tiap orang menulis 2-3 baris per hari: apa yang dikerjakan, kendala, rencana besok.
- **Log vibe coding:** simpan prompt penting dan hasilnya di `AI_LOG.md`, termasuk bagian yang kalian revisi sendiri.
- **Screenshot** progres di akhir tiap fase (akhir hari 3 dan hari 7).
- **Daily sync** 10 menit (chat atau voice).

## 14. Milestone Harian

Target diringkas menjadi **7 hari**, dihitung dari hari mulai kalian. Hari 1 dan 2 sudah berlalu, jadi pengerjaan fitur tersisa di hari 3-6, sementara hari 7 dipakai sepenuhnya untuk integrasi dan finalisasi. Firebase dipakai sejak hari 1, jadi tidak ada tahap migrasi dari penyimpanan lokal.

Aturan penting dari pemadatan ini: **Kriteria Selesai (bagian 16) harus lunas di akhir hari 5.** Hari 6 adalah hari penyangga, isinya menuntaskan sisa hari 3-5 ditambah fitur yang tidak disyaratkan bagian 16. Dengan begitu, bila hari 6 meleset, aplikasi tetap memenuhi kriteria selesai dan tetap bisa direview di hari 7.

Integrasi dilakukan setiap hari, bukan hanya di hari 7: sebelum mulai ngoding dan sebelum membuka PR, tiap orang menjalankan `git checkout main && git pull` lalu `git merge main` ke branch sendiri. Konflik diselesaikan di branch masing-masing.

### Hari 1-2 (sudah berlalu)

| Hari | A: Akun, Task, Kandang | B: Subtask, Detail, Menetas, Profil | C: Notifikasi dan History |
| --- | --- | --- | --- |
| **1** | Selesai: project Firebase, `flutterfire configure`, repo dan struktur folder, model `Task` dan `Subtask`, inisialisasi Firebase di `main.dart`. Lebih awal dari jadwal: `AuthService`, layar Login, Daftar, Lupa Password, dan AuthGate | Selesai: model `Subtask` disepakati bersama, `EggWidget` tahap utuh, retak 1-3, busuk, dan anak ayam | Selesai: konfigurasi notifikasi Android (manifest, channel, boot receiver), notifikasi tes muncul di HP asli, fallback zona waktu |
| **2** | Selesai: `TaskService` dan `TaskProvider` (stream, tambah, ubah, hapus), aturan keamanan Firestore terpasang dan diuji, review PR B dan C | Selesai: titik pertemuan subtask di `TaskProvider` (`addSubtask`, `toggleSubtask`, `deleteSubtask`, `hatchTask`) | **Belum terkejar:** `schedule(task)` dan `cancel(task)` belum ada. Dikejar di hari 3 |

### Hari 3-5: pengerjaan fitur, lalu kode dibekukan

Seluruh penulisan kode selesai di akhir **hari 5**. Hari 6 dan 7 tidak menerima fitur baru, hanya integrasi, perbaikan bug, dan finalisasi.

| Hari | A: Akun, Task, Kandang | B: Subtask, Detail, Menetas, Profil | C: Notifikasi dan History |
| --- | --- | --- | --- |
| **3** | Kandang sesungguhnya (daftar, kartu, urutan Bagian 7, state kosong). Form Telur utuh: tambah, edit, hapus, validasi judul dan deadline, pilihan pengingat, prioritas, subtask awal. Geser kartu untuk hapus dengan konfirmasi. Memanggil `schedule`/`cancel` | Layar Detail Telur utuh: telur besar, daftar subtask dengan checkbox, tambah dan hapus subtask, bar progres, tahap retakan otomatis dari subtask | `schedule(task)` dan `cancel(task)`, jadwal dari `Task` (pengingat dan deadline dengan `notifId`), pilihan H-menit (5, 10, 30, 60), peringatan bila waktu pengingat sudah lewat, jadwal ulang semua telur saat app dibuka |
| **4** | Hitungan anak ayam hari ini dan reset harian. Telur busuk: status, bagian terpisah di Kandang, hitungan "menetas terlambat". Validasi kasus tepi (tanpa deadline, deadline lewat, judul hanya spasi) | Tombol Tetaskan dengan konfirmasi, `hatchedAt`, lama mengeram, animasi menetas, timer mengeram berjalan, Detail hanya-baca untuk telur yang sudah menetas | History: daftar ayam menetas per tanggal, label "terlambat", filter Semua / 7 hari / Bulan ini. Batalkan notifikasi saat telur menetas dan saat dihapus |
| **5** | Menuntaskan sisa. Sambungkan tap kartu ke Detail milik B, buang semua kode sementara, samakan tema warna, rapikan state kosong | Profil: nama, tombol Keluar beserta pembatalan notifikasi. Menuntaskan sisa Detail dan animasi | README berisi cara pakai dan screenshot. Menuntaskan sisa History |
| **5** (kalau waktu cukup) | Banner offline | Dark mode dan default pengingat di Profil (`settings_provider`) | Rekor tercepat dan terlama, streak harian, tombol "Tunda 10 menit" |

**Akhir hari 5: kode dibekukan.** Setelah titik ini hanya perbaikan bug yang boleh masuk.

### Hari 6: integrasi dan bug bash (bertiga)

| Sesi | Isi |
| --- | --- |
| **Pagi** | Semua branch ter-merge ke `main`. Jalankan end-to-end di HP asli. Periksa Kriteria Selesai (Bagian 16) satu per satu dan centang |
| **Siang** | Tes silang: tiap orang mengetes fitur orang lain di HP asli, bug dicatat di GitHub Issues |
| **Sore** | Perbaikan bug lewat branch kecil dan PR. Uji isolasi data dengan dua akun berbeda |

### Hari 7: final (bertiga)

| Sesi | Isi |
| --- | --- |
| **Pagi** | Sisa bug. Uji notifikasi di HP bersistem Android 12 ke atas bila ada di antara anggota tim |
| **Siang** | `dart format .`, hapus kode mati dan komentar sisa. Lengkapi `PROGRESS.md` dan `AI_LOG.md`, pastikan README berisi screenshot |
| **Sore** | Daftarkan SHA-1 release, build APK release, tag `v1.0`, siapkan akun dan data contoh untuk demo, latihan presentasi |

### Milestone Pembaruan Desain: Ergon Design System v2.1 (1 Milestone per Anggota)

Milestone khusus pembaruan tampilan dan identitas visual aplikasi ke **Ergon** berdasarkan panduan interaktif di `docs/design-system.html`. Fokus milestone ini **murni pada perbaikan desain, konsistensi komponen, ikon flat 2D, aset telur & anak ayam baru, serta hiasan grafis shape oranye–kuning** — tanpa mengubah struktur Firestore maupun logika bisnis di Bagian 7 dan 9.

**Prinsip visual wajib untuk seluruh anggota:**
- Nama aplikasi tampil di UI: **Ergon** (tetap patuh pada aturan bahasa to-do list netral di Bagian 1).
- **100% Flat 2D Vector:** hindari ikon 3D, gradasi glossy, dan emoji OS (`🥚🐣🐤🪹🪺💨🌐🔥`).
- **Spektrum Warna & Hiasan Shape:** gunakan palet **Ergon Orange → Sunlit Yellow** (`#E85D1A`, `#F27B21`, `#F79B26`, `#FBBF24`, `#FDE047`, `#FEF3C7`) dengan kanvas *Warm Canvas* (`#FAF7F2` / Dark `#141210`), kartu *1px hairline border*, font `Plus Jakarta Sans` + `JetBrains Mono` (*tabular-nums*), dan 10 *Bauhaus geometric shapes* sebagai aksen proporsional (*corner trim*, banner auth, dan konfeti selesai).

| Anggota | Milestone Desain (Branch Disarankan) | Lingkup Pekerjaan Spesifik | Definisi Selesai (DoD) |
| --- | --- | --- | --- |
| **A: Tema Global, Auth & Tab Tugas** | **Milestone A — Redesign Fondasi Tema, Auth, Beranda & Form** (`a/redesign-ergon`) | 1. Buat tema global Light & Dark Ergon di `lib/main.dart` / `lib/theme/ergon_theme.dart` (warna, tipografi `Plus Jakarta Sans` + `JetBrains Mono`, radius 8/12/16/20px, 1px hairline border, tombol, input, chip).<br>2. Perbarui `SplashGate`, `LoginScreen`, `RegisterScreen`: ganti nama ke **Ergon**, pasang Brand Mark flat 2D, tambahkan banner hiasan shape oranye–kuning di header auth, ganti emoji `🌐` tombol Google dengan ikon SVG Google resmi.<br>3. Redesign `CoopScreen` (bottom navigation bar 3 tab dengan ikon flat 2D), `KandangScreen`, `TodaySummary` (cincin progres, *corner trim* shape oranye–kuning, baris *mini chick* flat 2D), `TaskCard` (berjalan, 100% siap, terlewat), `SectionHeader`, `OfflineBanner`, `EmptyState` Tugas, serta `TaskFormScreen` + `TaskFormFields`. | Tema Light & Dark aktif konsisten; layar Splash, Login, Daftar, Tugas, dan Form sesuai mockup `docs/design-system.html`; tidak ada emoji tersisa di seluruh layar milik A. |
| **B: Pustaka Aset Flat 2D, Shape Kit, Detail & Profil** | **Milestone B — Aset Flat 2D, Shape Kit, Detail, Animasi & Profil** (`b/redesign-ergon`) | 1. Bangun ulang `EggWidget` ke 7 state **Flat 2D Vector** (`stage0`, `stage1`, `stage2`, `stage3`, `rotten`, `hatched`, `late`) plus varian `miniHatched`, `miniLate`, `ErgonBrandMark`, dan ilustrasi `EmptyState` (Tugas & Riwayat) lewat `flutter_svg` atau `CustomPainter`.<br>2. Buat komponen reusable **Ergon Shape Kit** (`lib/widgets/ergon_shapes.dart`) berisi 10 bentuk geometris oranye–kuning + helper *corner trim* & *shape burst* untuk dipakai bersama A dan C.<br>3. Redesign `DetailScreen` (hero telur flat 2D besar, status chip, kartu metadata bersih, bar progres, checklist subtask modern, tombol CTA `Selesaikan`), `HatchAnimationDialog` (animasi goyang + *shape burst* geometris oranye–kuning + anak ayam flat 2D), dan `ProfileScreen` (kartu profil dengan *corner trim*, grup pengaturan rapi, tombol keluar). | Seluruh 7 state telur/ayam dan 10 hiasan shape tampil tajam di semua ukuran layar (nol 3D, nol emoji); animasi selesai 2 detik berjalan mulus untuk tepat waktu & terlambat; Detail & Profil tampil rapi di Light/Dark Mode. |
| **C: Tab Riwayat, Statistik, Branding Notifikasi & QA Visual** | **Milestone C — Redesign Riwayat, Statistik, Branding Ergon & Audit Visual** (`c/redesign-ergon`) | 1. Redesign `HistoryStats` (kartu Streak & Rekor dengan *corner trim* shape oranye–kuning, ikon api/petir/jam pasir flat 2D, angka durasi monospace *tabular-nums*) dan `HistoryScreen` (`SegmentedButton` filter modern, header tanggal rapi, kartu riwayat dengan anak ayam flat 2D & badge `Terlambat`, serta `EmptyState` Riwayat flat 2D).<br>2. Perbarui identitas aplikasi dari "Kandang Telur" menjadi **Ergon** pada metadata/label aplikasi (`AndroidManifest.xml`, `web/manifest.json`, nama channel notifikasi bila relevan tanpa mengubah skema `notifId`).<br>3. Lakukan audit QA visual lintas semua 9 layar di Light & Dark Mode pada HP asli (cek kontras, kepatuhan PRD §1, nol emoji/ikon 3D tersisa) lalu perbarui screenshot terbaru di `docs/screenshots/` dan `README.md`. | Tab Riwayat & Statistik sesuai `docs/design-system.html`; label aplikasi & notifikasi konsisten memakai **Ergon**; screenshot terbaru di `docs/screenshots/` dan `README.md` terbarui tanpa bug layout di Light/Dark Mode. |

**Titik pertemuan Milestone Desain (agar paralel tanpa saling blokir):**
- **Hari pertama milestone:** **A** merge `ergon_theme.dart` lebih dulu ke `main`, dan **B** merge kontrak widget `EggWidget` + `ergon_shapes.dart` (minimal stub/versi awal) ke `main`, agar A, B, dan C langsung memakai token warna, aset flat 2D, dan shape kit yang sama.
- Semua perubahan dikerjakan lewat branch masing-masing (`a/redesign-ergon`, `b/redesign-ergon`, `c/redesign-ergon`) lalu digabung ke `main` lewat Pull Request.

### Yang dipotong dari rencana 14 hari

Dipotong mengikuti urutan paling bawah di Bagian 15, sehingga tidak ada fitur wajib maupun login yang hilang dan Kriteria Selesai (Bagian 16) tetap utuh:

- Grafik anak ayam 7 hari terakhir (`fl_chart`) di History.
- Tombol Tunda langsung dari notifikasi (sudah ditandai opsional sejak awal).
- Variasi animasi khusus untuk menetas terlambat. Cukup dibedakan lewat teks dan warna pada animasi yang sama.
- Polish UI beriterasi. Dilipat ke hari 5 dan 6.

Empat hal di baris "kalau waktu cukup" hari 5 juga bukan syarat Bagian 16. Bila hari 5 mulai sesak, potong dari baris itu dulu, jangan dari baris wajib.

### Risiko yang harus disadari

Sisa pekerjaan rencana 14 hari dipadatkan ke tiga hari kerja. Konsekuensinya nyata dan sebaiknya tidak dipura-purakan:

- **Tidak ada hari penyangga lagi.** Pada rencana 7 hari sebelumnya, hari 6 menampung keterlambatan. Sekarang keterlambatan hari 3 langsung menekan hari 4.
- **Orang C memegang beban paling berat di hari 3**, yaitu empat butir pekerjaan yang semula tersebar di hari 3, 4, dan 5. Bila ada yang perlu dibantu atau dialihkan, di situ tempatnya.
- **Mutu kode akan menurun.** Bagian 12 tetap berlaku (tanpa komentar, file sekitar 200 baris, `dart format` sebelum commit), tetapi review PR akan lebih dangkal. Hari 6 sengaja diisi tes silang untuk menangkap apa yang lolos dari review.

### Status verifikasi di perangkat asli

Sudah terbukti jalan di HP Android asli (Xiaomi, hari 2):

- **Login Google.** SHA-1 debug ketiga anggota terdaftar, ketiganya Editor di Firebase Console, dan `signInWithGoogle()` berhasil sampai masuk ke aplikasi. Tidak ada lagi blokade yang menghalangi hari 3.
- **Notifikasi tes** (`show`) muncul di HP, diuji sejak hari 1.
- **Pengingat H-menit dan deadline muncul tepat waktu**, lewat tombol "Uji jadwal" di tab History. Keduanya muncul sesuai jadwal (1 menit dan 2 menit). Ini tidak bisa dibuktikan di Chrome karena `zonedSchedule()` melempar `UnsupportedError` di web.

Belum terbukti dan masih harus diuji di HP asli:

- **Notifikasi batal saat telur menetas dan saat dihapus** (Bagian 8.2). Menunggu Form Telur dan tombol Tetaskan di hari 4.
- **Perilaku izin di Android 13 ke atas.** Perangkat uji saat ini Android 11, sehingga izin runtime `POST_NOTIFICATIONS` (Android 13) dan izin alarm tepat waktu (Android 12) tidak pernah diminta: `requestPermission()` dan `canScheduleExactNotifications()` sama-sama jatuh ke nilai bawaan `true`. Justru jalur inilah yang paling sering gagal menurut Bagian 15. Wajib diuji ulang di HP B atau C bila ada yang bersistem Android 12 ke atas, paling lambat hari 7.
- **Isolasi data antar akun** dengan dua akun berbeda. Dijadwalkan hari 7.

SHA-1 *release* adalah hal terpisah dan baru dibutuhkan saat build APK release di hari 7.

Catatan lingkungan: Android SDK di mesin penyetel terpasang lewat Homebrew di `/opt/homebrew/share/android-commandlinetools`, bukan `~/Library/Android/sdk`, dan `platform-tools` tidak ada di PATH. Flutter tetap menemukannya, tetapi `adb` harus dipanggil dengan path lengkap.

## 15. Titik Rawan dan Antisipasi

- **Login Google di Android:** SHA-1 debug tiap anggota wajib didaftarkan di Firebase, dan SHA release untuk APK final. Bila lupa, login Google gagal dengan error yang tidak jelas. Cadangan: login email tetap jalan.
- **Notifikasi Android 12-14:** izin notifikasi dan alarm tepat waktu sering jadi masalah. Tes di HP asli sejak hari 2, bukan di akhir.
- **Aturan keamanan Firestore:** jangan biarkan mode test terbuka untuk umum. Pasang aturan per pengguna sejak hari 2.
- **Biaya Firebase:** tetap di plan gratis (Spark) dan jangan mengaktifkan fitur yang meminta upgrade. Aset gambar disimpan di dalam app, bukan di cloud.
- **Ketergantungan antar anggota:** `TaskProvider` dari A selesai hari 2. Sebelum itu B dan C memakai data dummy, jadi tidak ada yang menunggu.
- **Konflik merge:** `TaskProvider` dipakai bertiga. B dan C hanya menambah method lewat PR kecil terpisah.
- **Aset tidak konsisten:** pakai satu prompt gaya yang sama untuk semua gambar dan simpan di `AI_LOG.md`.
- **Waktu habis:** potong fitur dari urutan paling bawah (grafik, dark mode, rekor dan streak), jangan fitur wajib atau login.

## 16. Kriteria Selesai

- Bisa daftar dan masuk dengan email maupun Google, dan keluar dengan benar.
- Tugas bisa dibuat, diedit, dihapus, dan memiliki subtask. Data tersimpan di Firestore dan muncul lagi setelah app ditutup atau akun dipakai di perangkat lain.
- Reminder dan notif H-menit muncul tepat waktu di HP asli, dan batal saat tugas selesai atau dihapus.
- Tugas bisa diselesaikan, lama pengerjaannya tercatat, dan masuk Riwayat. Tugas yang lewat deadline tampil sebagai terlewat dan tetap bisa diselesaikan sebagai "selesai terlambat".
- Hitungan selesai hari ini kembali 0 di hari baru.
- Seluruh teks antarmuka memakai bahasa to-do list biasa, tanpa kata bertema peternakan (Bagian 1).
- Pengguna lain tidak bisa melihat data akun kita (diuji dengan dua akun).
- Repo berisi commit dari ketiga anggota, README, `PROGRESS.md`, dan `AI_LOG.md`.

## 17. Rencana Lanjutan: Input Tugas dari Teks Bebas

**Status: konsep, di luar lingkup v1.0.** Dikerjakan setelah kode dibekukan di hari 5 dan v1.0 ditag. Jangan diselipkan ke hari 3-5.

### Yang diinginkan

Satu kolom teks bebas di tab Tugas. Pengguna menulis kalimat biasa, aplikasi mengubahnya menjadi tugas terisi.

Contoh masukan:

> "tambahin tugas buat nyapu rumah hari ini tengat jam 11 malam ini"

Hasil yang diharapkan:

| Field | Nilai |
| --- | --- |
| `title` | Nyapu rumah |
| `dueAt` | hari ini, 23:00 |
| `reminderMinutes` | dari default pengingat di Profil, atau kosong |
| `priority` | 1 (sedang) |
| `subtasks` | kosong |

### Aturan wajib: selalu konfirmasi, jangan simpan diam-diam

Hasil olahan **tidak langsung ditulis ke Firestore**. Aplikasi membuka Form Tugas yang sudah terisi, pengguna memeriksa lalu menekan Simpan. Salah membaca jam atau tanggal itu wajar untuk fitur seperti ini; menyimpan tanpa konfirmasi membuat pengguna kehilangan kepercayaan dan harus membersihkan tugas yang salah.

### Dua pilihan teknis

**Pilihan A: parser aturan di dalam aplikasi (disarankan)**

- Kamus waktu berbahasa Indonesia: "hari ini", "besok", "lusa", nama hari, "jam 11 malam", "jam 7 pagi", "setengah 8", "sore", "siang".
- Kata penanda deadline: "tengat", "tenggat", "deadline", "sebelum", "paling lambat".
- Judul diambil dari sisa kalimat setelah frasa perintah ("tambahin tugas buat") dan frasa waktu dibuang.
- Prioritas dari kata seperti "penting" atau "santai".
- **Biaya nol, jalan tanpa internet, tidak ada kunci rahasia.** Keterbatasannya jelas: hanya mengerti pola yang didaftarkan, dan kalimat di luar pola akan jatuh ke judul apa adanya dengan deadline kosong. Itu kegagalan yang aman.
- Perkiraan: 1-2 hari, termasuk unit test untuk setiap pola waktu. Pola waktu adalah tempat bug bersembunyi, jadi tesnya wajib.

**Pilihan B: LLM lewat API**

- Jauh lebih lentur, mengerti kalimat yang tidak terduga tanpa perlu didaftarkan.
- **Kunci API tidak boleh ditanam di dalam aplikasi.** APK bisa dibongkar siapa pun dan kuncinya diambil, lalu dipakai atas tanggungan kalian. Ini bukan risiko teoretis, ini hal pertama yang dicari orang saat membongkar APK.
- Jalur yang benar: Cloud Functions sebagai perantara, kunci disimpan di server, aplikasi hanya memanggil fungsi itu.
- **Cloud Functions menuntut Firebase Blaze** (bayar sesuai pakai), sedangkan Bagian 15 mewajibkan tetap di Spark gratis. Jadi pilihan ini berarti melepas syarat tersebut dan menyiapkan penagihan.
- Perkiraan: 2-3 hari, ditambah biaya berjalan dan penanganan kuota serta kegagalan jaringan.

### Rekomendasi

**Pilihan A untuk v1.1.** Pilihan B hanya bila tim memang siap pindah ke Blaze dan menerima biayanya, dan bahkan saat itu tetap wajib lewat Cloud Functions, bukan kunci di aplikasi.

### Yang perlu diubah di model data

Tidak ada. Parser hanya mengisi field yang sudah ada di Bagian 9. Fitur ini murni lapisan masukan di atas Form Tugas, bukan jenis data baru.
