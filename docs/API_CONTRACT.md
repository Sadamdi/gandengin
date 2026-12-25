# Kontrak API

Alamat dasar: `/api/v1`. Bentuk lengkap tiap data ada di [openapi.json](openapi.json), yang bisa dibuka di Postman atau [Swagger Editor](https://editor.swagger.io/).

Sumbernya `backend/src/contract/`. Setelah mengubahnya, jalankan `pnpm contract`. Tes gagal jika `openapi.json` tertinggal.

## Memakai server tiruan

Dengan `MOCK_API=true`, endpoint yang belum dibuat dijawab data tiruan. Tidak ada AI yang dipanggil dan tidak ada email yang dikirim. Datanya hilang saat server dimatikan.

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

Asli berarti sudah dibuat di backend. Tiruan berarti baru dijawab server tiruan.

| Metode | Alamat | Fungsi | Login | Status |
|---|---|---|---|---|
| GET | `/health` | Cek server | | Asli |
| GET | `/programs?q=&category=` | Cari program | | Asli, data contoh |
| GET | `/programs/{id}` | Detail program | | Asli, data contoh |
| POST | `/auth/login` | Masuk | | Asli |
| GET | `/me` | Pengguna yang sedang masuk | Ya | Asli |
| POST | `/runs` | Beri tugas ke agent | Ya | Tiruan |
| GET | `/runs` | Riwayat agent | Ya | Tiruan |
| GET | `/runs/{id}` | Langkah dan hasil agent | Ya | Tiruan |
| GET | `/proposals` | Daftar proposal | Ya | Tiruan |
| GET, PATCH | `/proposals/{id}` | Baca dan ubah proposal | Ya | Tiruan |
| POST | `/proposals/{id}/submit` | Ajukan pengiriman email | Ya | Tiruan |
| GET | `/approvals?status=` | Daftar persetujuan | Ya | Tiruan |
| GET | `/approvals/{id}` | Detail persetujuan | Ya | Tiruan |
| POST | `/approvals/{id}/decision` | Setujui atau tolak | Ya | Tiruan |
| GET | `/scripts` | Daftar naskah | Ya | Tiruan |
| GET, PATCH | `/scripts/{id}` | Baca dan ubah naskah | Ya | Tiruan |
| POST | `/scripts/{id}/check` | Periksa klaim berisiko | Ya | Tiruan |
| GET | `/connections` | Akun terhubung | Ya | Tiruan |
| POST | `/connections/email/authorize` | Mulai izin email | Ya | Tiruan |
| DELETE | `/connections/email` | Putuskan email | Ya | Tiruan |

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
