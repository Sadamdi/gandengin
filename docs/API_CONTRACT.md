# Kontrak API

Alamat dasar: `/api/v1`. Bentuk lengkap tiap data ada di [openapi.json](openapi.json), yang bisa dibuka di Postman atau [Swagger Editor](https://editor.swagger.io/).

Sumbernya `backend/src/contract/`. Setelah mengubahnya, jalankan `pnpm contract`. Tes gagal jika `openapi.json` tertinggal.

## Memakai server tiruan

Dengan `MOCK_API=true` dan tanpa pengaturan AI, tugas agent, proposal, persetujuan, dan naskah dijawab data tiruan. Tidak ada AI yang dipanggil dan tidak ada email yang dikirim. Datanya hilang saat server dimatikan.

Akun tiruan: `demo@example.com` dengan kata sandi `demo`. Kalau `DATABASE_URL` diisi, pakai akun dari `db:seed`.

## Bentuk jawaban

```json
{ "success": true, "data": {} }
```

```json
{ "success": false, "error": { "code": "VALIDATION", "message": "Data yang dikirim tidak sesuai.", "details": [{ "path": "niche", "message": "..." }] } }
```

| Kode | HTTP | Yang dilakukan aplikasi |
|---|---|---|
| `VALIDATION` | 400 | Tandai kolom sesuai `details` jika ada, atau tampilkan `message` |
| `UNAUTHORIZED` | 401 | Hapus token, buka layar masuk |
| `FORBIDDEN` | 403 | Tampilkan `message` |
| `NOT_FOUND` | 404 | Tampilkan keadaan kosong |
| `CONFLICT` | 409 | Muat ulang data, lalu minta pengguna memeriksa lagi |
| `RATE_LIMITED` | 429 | Minta pengguna menunggu |
| `INTERNAL` | 500 | Tampilkan tombol coba lagi |

Daftar selalu berbentuk `{ "items": [] }`. Waktu memakai ISO 8601 UTC. Endpoint yang butuh login menerima `Authorization: Bearer <token>`.

## Endpoint

Semua endpoint sudah dibuat. Kalau database, model AI, atau persona belum diisi, `MOCK_API=true` menjawabnya dengan data tiruan.

| Metode | Alamat | Fungsi | Login | Status |
|---|---|---|---|---|
| GET | `/health` | Cek server | | Asli |
| GET | `/health/ready` | Cek database dan kesiapan server | | Asli |
| GET | `/programs?q=&category=` | Cari program | | Asli |
| GET | `/programs/{id}` | Detail program | | Asli |
| POST | `/auth/login` | Masuk | | Asli |
| POST | `/auth/register` | Buat akun lalu masuk | | Asli |
| POST | `/auth/guest` | Buat akun coba yang dihapus setelah 7 hari | | Asli |
| POST | `/auth/logout` | Keluar dan matikan sesi ini | Ya | Asli |
| GET | `/me` | Pengguna yang sedang masuk | Ya | Asli |
| POST | `/runs` | Beri tugas ke agent | Ya | Asli |
| GET | `/runs` | Riwayat agent | Ya | Asli |
| GET | `/runs/{id}` | Langkah dan hasil agent | Ya | Asli |
| GET | `/proposals` | Daftar proposal | Ya | Asli |
| GET, PATCH | `/proposals/{id}` | Baca dan ubah proposal | Ya | Asli |
| POST | `/proposals/{id}/submit` | Ajukan pengiriman email | Ya | Asli |
| GET | `/approvals?status=` | Daftar persetujuan | Ya | Asli |
| GET | `/approvals/{id}` | Detail persetujuan | Ya | Asli |
| POST | `/approvals/{id}/decision` | Setujui atau tolak | Ya | Asli |
| GET | `/scripts` | Daftar naskah | Ya | Asli |
| GET, PATCH | `/scripts/{id}` | Baca dan ubah naskah | Ya | Asli |
| POST | `/scripts/{id}/check` | Periksa klaim berisiko | Ya | Asli |
| GET | `/connections` | Akun terhubung | Ya | Asli |
| POST | `/connections/email/authorize` | Mulai izin email | Ya | URL authorization Gmail atau Google Workspace |
| DELETE | `/connections/email` | Putuskan email | Ya | Asli |

| POST | `/videos/render` | Mulai render video | Ya | Pekerjaan asynchronous |
| GET | `/videos/{id}` | Status render video | Ya | Asli |
| POST | `/videos/{id}/cancel` | Batalkan render video | Ya | Asli |
| GET | `/videos/{id}/signed-url` | Ambil alamat video sementara | Ya | Signed URL kedaluwarsa |

Callback OAuth Gmail berada di `GET /connections/email/callback`. Google memanggil endpoint ini tanpa bearer token. Server memvalidasi state sekali pakai, menyimpan token terenkripsi, lalu mengarahkan pengguna ke `APP_OAUTH_REDIRECT_URI`.

`POST /videos/render` menerima header opsional `Idempotency-Key`. Gunakan nilai yang sama saat mengulangi permintaan render supaya server mengembalikan job yang sama.

## Alur agent

`/programs` adalah pencarian biasa. Untuk rekomendasi beserta alasannya, beri tugas ke agent:

```json
{ "kind": "find_programs", "niche": "peralatan dapur" }
```

1. `POST /runs` langsung menjawab dengan status `running` dan daftar langkah.
2. Panggil `GET /runs/{id}` tiap 2 detik. Tampilkan `steps`, termasuk nama `tool`.
3. Berhenti saat status `succeeded` atau `failed`.
4. Baca `result`. Isinya rekomendasi program, `proposalId`, atau `scriptId` sesuai `kind`.

Jenis lain:

```json
{ "kind": "draft_proposal", "programId": "contoh-dapur-nusa", "creatorProfile": "Kreator dapur untuk anak kos" }
```

```json
{ "kind": "draft_script", "programId": "contoh-dapur-nusa", "durationSeconds": 30 }
```

Yang perlu ditangani aplikasi:

- Langkah bertambah selama tugas berjalan. Jangan menganggap jumlahnya tetap.
- `recommendations` bisa kosong kalau tidak ada program yang cocok.
- `failed` membawa `errorMessage` yang siap ditampilkan. Sediakan tombol ulangi.
- Naskah bisa jadi tetapi pemeriksaannya gagal. Tandanya `checkedAt` bernilai null, jadi tulis "Belum diperiksa", bukan "Aman".
- `restrictions` di hasil pencarian bisa belum lengkap. Ambil `GET /programs/{id}` untuk layar detail. Kalau tetap kosong, tulis "Syarat tidak tercatat".
- Tugas ketiga yang berjalan bersamaan dijawab `RATE_LIMITED`.

## Alur persetujuan

1. Isi `recipientEmail` lewat `PATCH /proposals/{id}` dengan `version` terakhir.
2. `POST /proposals/{id}/submit` membuat persetujuan. Email belum terkirim.
3. Tampilkan `preview` dan `impact` secara utuh.
4. Kirim keputusan bersama `contentHash` dari persetujuan yang sedang tampil:

```json
{ "decision": "approve", "contentHash": "..." }
```

Mengubah proposal membuat persetujuan lama berstatus `superseded`. Persetujuan yang sudah diputuskan, sudah batal, atau berbeda `contentHash` dijawab `CONFLICT`.

Jika `execution.mode` bernilai `demo`, aplikasi wajib menulis bahwa pengiriman hanya simulasi.
