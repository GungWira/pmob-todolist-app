# PRD & Milestone: Kandang Telur

Aplikasi to-do list Flutter bertema peternakan ayam. Tim 3 orang, durasi 14 hari.

## 1. Ringkasan

**Narasi:** kamu adalah peternak yang mengerami telur (tugas) sampai menetas jadi anak ayam.

| Konsep | Arti di aplikasi |
| --- | --- |
| Tambah task | Telur baru mulai dierami |
| Nama task | Nama ayam |
| Subtask | Retakan cangkang, makin banyak selesai makin retak |
| Tandai selesai | Telur menetas jadi anak ayam |
| Waktu mengeram | Selisih waktu dibuat sampai menetas |
| Lewat deadline | Telur busuk (masih bisa ditetaskan sebagai "menetas terlambat") |
| Reset harian | Hitungan anak ayam hari ini kembali 0, data tetap tersimpan di history |

## 2. Tujuan

- Aplikasi jadi dan berjalan di Android dalam 2 minggu.
- Semua anggota menulis kode di fitur utuh miliknya sendiri (UI + logika + data).
- Proses terdokumentasi lewat commit, PR, dan log harian.

## 3. Ruang Lingkup Fitur

### Wajib (dari tugas)

1. **Reminder to-do:** notifikasi pada waktu deadline.
2. **Notif H-sekian menit:** pengguna memilih berapa menit sebelum deadline (5, 10, 30, 60).
3. **Subtask:** tiap telur punya daftar subtask dengan progres retakan.

### Fitur tema

4. Halaman **Kandang** (telur hari ini + jumlah anak ayam hari ini).
5. **Menetas** dengan animasi dan pencatatan waktu mengeram.
6. **History** semua ayam yang pernah menetas (nama, tanggal, lama mengeram).
7. **Telur busuk** untuk task lewat deadline.

### Akun dan data

8. **Login** dengan Google atau email, termasuk daftar dan lupa password.
9. **Firestore:** data tiap akun tersimpan di cloud, tersinkron antar perangkat, dan tetap bisa dipakai tanpa internet.

### Tambahan

10. Prioritas (kecil, sedang, besar).
11. Snooze dari notifikasi.
12. Rekor (ayam tercepat dan paling lama mengeram) dan streak harian.
13. Dark mode (kandang malam).
14. **Highlight:** grafik statistik anak ayam per hari (fl\_chart).

Jika waktu mepet, korbankan urutan paling bawah: 14, lalu 13, lalu 12.

## 4. Halaman dan Navigasi

&#91;embedded content: peta halaman · 9 layar, 3 tab\]

Pengguna yang belum login hanya melihat Login dan Daftar. Setelah masuk, tiga tab (Kandang, History, Profil) selalu tersedia. Form Telur dan Detail Telur dibuka dari Kandang, Detail juga dari History (hanya-baca), dan Animasi Menetas muncul setelah tombol Tetaskan.

## 5. Alur Pengguna

&#91;embedded content: alur utama · dari buka app sampai masuk History, 2 percabangan\]

Telur selalu bisa ditetaskan. Bila deadline terlewat, telur ditandai busuk dan hasilnya "menetas terlambat", tetap masuk History dan tetap menambah hitungan anak ayam hari itu. Subtask yang dicentang selama mengeram membuat cangkang makin retak.

## 6. Spesifikasi Halaman

Sembilan layar. Navigasi bawah punya tiga tab: Kandang, History, Profil.

### 6.1 Splash dan Auth Gate

- Cek status login Firebase saat app dibuka, sambil menampilkan logo telur.
- Sudah login → Kandang. Belum → Login.

### 6.2 Login

- **Isi:** logo, kolom email, kolom password, tombol Masuk, tombol Masuk dengan Google, tautan Daftar, tautan Lupa password.
- **Aksi:** validasi lalu masuk dengan email/password atau akun Google. Lupa password mengirim email reset dari Firebase.
- **Kondisi khusus:** tombol menampilkan loading saat proses. Pesan error berbahasa Indonesia untuk email atau password salah, akun belum terdaftar, dan tidak ada internet.

### 6.3 Daftar

- **Isi:** nama panggilan, email, password (minimal 6 karakter), konfirmasi password.
- **Aksi:** membuat akun, menyimpan nama panggilan, membuat dokumen `users/{uid}`, lalu masuk ke Kandang.
- **Kondisi khusus:** pesan error bila email sudah dipakai atau konfirmasi password tidak sama.

### 6.4 Kandang (tab 1)

- **Isi:** sapaan "Halo, {nama}"; kartu ringkasan berisi jumlah anak ayam hari ini dan jumlah telur yang sedang dierami; daftar telur mengeram diurutkan dari deadline terdekat (tanpa deadline di paling bawah); bagian terpisah "Telur busuk" untuk yang lewat deadline.
- **Kartu telur:** gambar telur sesuai tahap retakan, judul, sisa waktu ("2 j lagi"), chip prioritas, progres subtask ("2/5"), dan lama mengeram yang berjalan.
- **Aksi:** tombol "+ Telur baru" membuka Form Telur. Tap kartu membuka Detail. Geser kartu ke kiri untuk hapus (dengan konfirmasi).
- **Kondisi khusus:** kosong → ilustrasi kandang dan teks "Kandang kosong, tambah telur pertamamu". Offline → banner kecil "Offline, data disinkronkan nanti".

### 6.5 Form Telur (tambah dan edit)

- **Isi:** judul (wajib, maksimal 60 karakter), deadline (tanggal + jam, opsional), pengingat sebelum deadline (tidak ada, 5, 10, 30, atau 60 menit; aktif hanya bila deadline diisi), prioritas (kecil, sedang, besar; default sedang), subtask awal (maksimal 10, opsional).
- **Aksi:** Simpan membuat atau memperbarui dokumen, menjadwalkan ulang notifikasi, lalu kembali ke Kandang.
- **Kondisi khusus:** deadline saat membuat harus di masa depan. Bila waktu pengingat sudah lewat (misalnya deadline 20 menit lagi, pengingat 30 menit), tampilkan peringatan dan hanya notifikasi deadline yang dijadwalkan.

### 6.6 Detail Telur

- **Isi:** gambar telur besar sesuai tahap retakan, judul (nama ayam), tanggal dibuat, deadline, lama mengeram yang berjalan, status, bar progres, daftar subtask dengan checkbox, kolom tambah subtask, dan tombol besar "Tetaskan".
- **Aksi:** centang subtask memperbarui progres dan retakan. Geser subtask untuk hapus. Menu titik tiga berisi Edit dan Hapus. Tombol "Tunda 10 menit" muncul bila pengingat sudah lewat dan telur belum menetas.
- **Tetaskan:** bila masih ada subtask belum selesai, tampil dialog konfirmasi. Setelah itu animasi menetas, lalu kembali ke Kandang.
- **Kondisi khusus:** telur yang sudah menetas tampil hanya-baca dengan ringkasan lama mengeram.

### 6.7 Animasi Menetas

- Overlay penuh sekitar 2 detik: telur bergoyang, retak, anak ayam muncul.
- Teks "{judul} menetas! Mengeram {durasi}" dan tombol "Lihat Kandang".
- Menetas terlambat memakai anak ayam lesu dan teks "menetas terlambat".

### 6.8 History (tab 2)

- **Isi:** bagian atas berisi streak, rekor ayam tercepat dan terlama menetas, serta grafik batang anak ayam 7 hari terakhir. Di bawahnya daftar ayam yang pernah menetas, dikelompokkan per tanggal (terbaru dulu): nama, jam menetas, lama mengeram, dan label "terlambat" bila perlu.
- **Aksi:** filter Semua, 7 hari, atau Bulan ini. Tap item membuka Detail hanya-baca.
- **Kondisi khusus:** kosong → "Belum ada ayam yang menetas".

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
| Pengingat H-sekian menit | `dueAt` dikurangi `reminderMinutes` | Telur hampir menetas | "{judul}" tinggal {X} menit lagi. Ayo dierami! |
| Deadline | `dueAt` | Waktunya menetas | Telur "{judul}" sudah sampai deadline. Tetaskan sebelum busuk! |
| Tunda | Waktu sekarang + 10 menit | Telur masih menunggu | "{judul}" belum menetas. Ditunda 10 menit. |

Tap notifikasi membuka Detail telur yang bersangkutan.

### 8.2 Kapan dijadwalkan dan dibatalkan

| Kejadian | Tindakan |
| --- | --- |
| Telur dibuat atau diedit | Batalkan notifikasi lama, jadwalkan pengingat dan deadline yang baru (hanya yang waktunya masih di masa depan) |
| Telur menetas atau dihapus | Batalkan semua notifikasinya |
| App dibuka atau login di perangkat baru | Jadwalkan ulang semua telur yang belum menetas dari data Firestore |
| Keluar (logout) | Batalkan semua notifikasi lokal |
| HP restart | Notifikasi terjadwal dipulihkan lewat boot receiver bawaan plugin (diatur di `AndroidManifest.xml`) |

Setiap telur menyimpan `notifId`, dibuat saat telur dibuat. Pengingat memakai `notifId`, deadline memakai `notifId + 1`, dan tunda memakai `notifId + 2`.

Karena satu telur memakai beberapa id berurutan, `notifId` tidak boleh sekadar angka acak: dua telur yang kebetulan mendapat angka berdekatan akan saling menimpa notifikasi, dan membatalkan telur yang satu ikut membatalkan telur yang lain. Aturannya:

- `notifId` selalu **kelipatan 10**, sehingga tiap telur memiliki blok `notifId` sampai `notifId + 9` untuk dirinya sendiri.
- Nilainya dijamin belum dipakai telur lain milik pengguna yang sama (dicek di `TaskProvider.generateNotifId`).
- Rentang `990000` ke atas dicadangkan untuk notifikasi uji coba, jadi id telur asli selalu di bawahnya.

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
- **Aset:** generate dengan AI, satu gaya yang sama (telur utuh, retak sedikit, retak banyak, busuk, anak ayam, latar kandang). Cadangan: emoji dan gambar sederhana buatan sendiri.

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
- Telur bisa dibuat, diedit, dihapus, dan memiliki subtask. Data tersimpan di Firestore dan muncul lagi setelah app ditutup atau akun dipakai di perangkat lain.
- Reminder dan notif H-menit muncul tepat waktu di HP asli, dan batal saat telur menetas atau dihapus.
- Telur menetas, durasi mengeram tercatat, dan masuk History. Telur yang lewat deadline tampil busuk dan bisa ditetaskan sebagai "menetas terlambat".
- Hitungan anak ayam hari ini kembali 0 di hari baru.
- Pengguna lain tidak bisa melihat data akun kita (diuji dengan dua akun).
- Repo berisi commit dari ketiga anggota, README, `PROGRESS.md`, dan `AI_LOG.md`.
