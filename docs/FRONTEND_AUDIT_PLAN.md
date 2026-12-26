# Audit dan rencana frontend Gandengin

Tujuan rencana ini adalah menetapkan bagian frontend yang masih kurang, membedakan jalur yang sudah terhubung dari fitur yang masih demo, lalu menyusun pekerjaan yang bisa diverifikasi sebelum implementasi dimulai.

## In scope

- Memetakan seluruh route Flutter ke halaman, repository, endpoint backend, serta state loading/error.
- Menutup celah integrasi yang diperlukan untuk frontend production-ready.
- Menyediakan jalur nyata untuk koneksi email, daftar proposal, filter kategori, health check, dan video.
- Menyiapkan kriteria verifikasi melalui tes Flutter dan pemeriksaan kontrak API.

## Temuan saat audit awal

- Alur utama sudah tersambung dari autentikasi, pencarian program, agent run, proposal, approval, naskah, pemeriksaan klaim, riwayat, sampai mode baca.
- Target yang dipilih adalah **frontend production-ready lengkap**. Jalur yang masih simulasi perlu memiliki kontrak backend dan keadaan UI yang siap dipakai pada deployment nyata.
- Koneksi email masih mode simulasi. Backend belum menyediakan OAuth email live dan halaman Akun masih menampilkan status statis.
- Backend memiliki `GET /proposals`, tetapi frontend belum memiliki repository atau halaman daftar proposal.
- Chip kategori pada halaman Cari memfilter hasil yang sudah dimuat di perangkat. Parameter `category` belum dikirim ke backend.
- `GET /health` tersedia, tetapi belum dipakai frontend sebagai pemeriksaan status server.
- Render video penuh, penggabungan video, dan unggah video belum menjadi jalur frontend.
- Tes widget sudah menelusuri route utama dengan server palsu. Pemeriksaan Flutter lokal tertahan karena Dart 3.13.2 terpasang, sedangkan proyek meminta Dart `^3.13.7`.

## Status setelah implementasi

- Temuan utama sudah ditutup dengan repository, route, halaman, kontrak, migration, dan mock response yang sesuai.
- OAuth Gmail live tersedia bila `GMAIL_CLIENT_ID`, `GMAIL_CLIENT_SECRET`, `GMAIL_REDIRECT_URI`, dan `OAUTH_ENCRYPTION_KEY` disediakan. Tanpa konfigurasi tersebut, UI menampilkan mode simulasi secara jujur.
- Render video memakai worker proses FFmpeg, storage S3 privat, dan signed URL yang berumur terbatas. Worker belum dieksekusi terhadap bucket deployment dalam sesi ini karena kredensial storage tidak tersedia.
- Callback Gmail sudah mengarahkan kembali ke `APP_OAUTH_REDIRECT_URI`. Flutter menyediakan aksi Segarkan setelah browser kembali. Listener deep link native dan deklarasi scheme Android/iOS belum ditambahkan karena target platform deployment belum ditentukan.
- Android sekarang mendaftarkan scheme `gandengin://oauth/email` dan Flutter menerima callback melalui channel native. iOS masih memerlukan target build dan konfigurasi platformnya jika aplikasi akan dirilis ke iOS.
- Render video sekarang memakai antrean database dengan worker polling, retry sampai tiga kali, dan penghentian proses FFmpeg saat dibatalkan.
- Endpoint render video menerima `Idempotency-Key` untuk mencegah job ganda ketika jaringan mengulang permintaan.
- Backend memiliki request ID, readiness probe database, validasi environment production, serta revokasi token Gmail saat disconnect.
- Verifikasi terakhir berhasil dengan backend lint, type-check, test 26 lulus, Flutter analyzer tanpa isu, dan test widget 22 lulus menggunakan Dart 3.13.2 lokal. Constraint `pubspec.yaml` tetap `^3.13.7` sesuai repository.

## Walkthrough alur utama

```text
Login atau akun coba
  -> Beranda
  -> Cari program atau minta agent mencari
  -> POST /runs
  -> GET /runs/{id} sampai selesai
  -> Detail program atau dokumen hasil
  -> Edit proposal atau naskah
  -> Approval dengan contentHash
  -> Mode simulasi pengiriman atau mode baca naskah
```

## Keputusan yang sudah dibuat

- Target penyelesaian adalah frontend production-ready lengkap.
- Provider email adalah Gmail atau Google Workspace melalui OAuth. Pengiriman dilakukan dari akun pengguna yang terhubung.
- Backend menerima callback Gmail, menyimpan hasil authorization, lalu mengarahkan pengguna kembali ke aplikasi. Frontend membaca status koneksi melalui endpoint backend.
- Koneksi email live memerlukan kontrak untuk memulai authorization, membaca status koneksi, mencabut izin, menangani penolakan, dan meminta authorization ulang saat token kedaluwarsa.
- Video dirender sebagai pekerjaan asynchronous oleh worker backend dengan FFmpeg. Hasil disimpan di storage privat dan diberikan ke frontend melalui signed URL yang kedaluwarsa.

## Rencana implementasi

### 1. Samakan toolchain dan baseline

- Gunakan Flutter/Dart yang memenuhi constraint `frontend/pubspec.yaml`.
- Jalankan `flutter pub get`, `flutter analyze`, dan `flutter test` sebelum perubahan sebagai baseline.
- Catat kegagalan baseline dan pastikan server demo tetap dapat dipakai untuk pengujian.

### 2. Selesaikan kontrak backend yang menjadi dependensi frontend

- Email menyediakan authorization URL, status koneksi, hasil callback backend, pencabutan izin, dan keadaan token kedaluwarsa.
- Email menyimpan token di backend dan tidak pernah mengirim token ke Flutter atau model AI.
- Video menyediakan pembuatan pekerjaan render dari naskah, status pekerjaan, pembatalan, kegagalan, dan permintaan signed URL untuk hasil.
- Proposal menyediakan daftar proposal agar pengguna dapat membuka proposal lama tanpa harus melalui riwayat run.
- Program menerima `category` dari frontend sehingga filter kategori dapat dijalankan server-side.
- Health menyediakan status layanan yang dapat dipakai untuk pesan koneksi dan pemeriksaan deployment.

### 3. Tambahkan data layer Flutter

- `ConnectionRepository` memuat status Gmail, memulai authorization, membuka browser sistem, menyegarkan status setelah redirect, dan memutuskan koneksi.
- `ProposalRepository` menambah daftar proposal serta pemetaan keadaan draft, menunggu persetujuan, terkirim, ditolak, dan gagal.
- `ProgramRepository.search` menerima `category` dan mengirimkannya ke backend.
- `HealthRepository` atau service ringan membaca status backend tanpa mencampur health check dengan data halaman.
- `VideoRepository` membuat render job, melakukan polling dengan backoff, membatalkan job, dan meminta signed URL.

### 4. Lengkapi navigasi dan layar

- Halaman Akun menampilkan status Gmail, tombol hubungkan, proses authorization, reauthorization, putuskan koneksi, dan pesan error yang bisa dipulihkan.
- Tambahkan daftar proposal yang dapat dibuka dari Akun atau Beranda, lalu menuju halaman proposal yang sudah ada.
- Halaman Cari mengirim filter kategori ke server dan mempertahankan keadaan loading, data kosong, serta error.
- Tambahkan indikator health yang tidak mengganggu alur utama dan memberi jalan untuk mencoba lagi saat server tidak tersedia.
- Studio menyediakan aksi render video, status antrean, progres, batal, gagal, selesai, pemutaran, dan pengunduhan melalui signed URL.
- Mode simulasi tetap ditampilkan ketika deployment memakai demo email.

### 5. Uji keadaan produksi

- Tes repository untuk respons sukses, `401`, `409`, `429`, timeout, jaringan putus, callback OAuth ditolak, token kedaluwarsa, render gagal, dan signed URL kedaluwarsa.
- Tes widget untuk navigasi baru, pembukaan browser OAuth, refresh status koneksi, daftar proposal, filter kategori, render job, dan pemutaran hasil.
- Tes integrasi untuk satu alur penuh dari menghubungkan Gmail sampai proposal disetujui dan dikirim.
- Tes integrasi untuk membuat naskah, merender video, menunggu worker, lalu membuka hasil dari signed URL.
- Jalankan pemeriksaan backend, `flutter analyze`, dan `flutter test` pada toolchain yang sesuai.

## Kontrak kandidat

Nama endpoint final mengikuti keputusan kontrak di backend. Bentuk berikut menjadi batas minimum yang perlu tersedia.

```text
GET    /connections
POST   /connections/email/authorize
DELETE /connections/email

GET    /proposals

POST   /videos/render
GET    /videos/{id}
POST   /videos/{id}/cancel
GET    /videos/{id}/signed-url

GET    /health
```

## Kriteria selesai

- Setiap route target memiliki halaman, jalur navigasi, sumber data, loading state, error state, dan endpoint yang jelas.
- Tidak ada tombol target yang hanya mengubah UI tanpa melakukan aksi yang diharapkan.
- Status email live dan mode simulasi terlihat jelas di UI.
- Kontrak API frontend dan backend cocok untuk semua jalur target.
- Tes widget dan tes repository mencakup jalur berhasil, gagal jaringan, unauthorized, conflict, dan data kosong.
- Tes integrasi mencakup authorization email, token kedaluwarsa, pekerjaan render, hasil berkas, dan kegagalan layanan.
