# Kontrak API

Alamat dasar: `/api/v1`. Tulis perubahan di sini sebelum mengubah server dan aplikasi.

Berhasil:

```json
{ "success": true, "data": {} }
```

Gagal:

```json
{ "success": false, "error": { "code": "VALIDATION", "message": "Data yang dikirim tidak sesuai." } }
```

Kode galat: `VALIDATION` 400, `UNAUTHORIZED` 401, `FORBIDDEN` 403, `NOT_FOUND` 404, `CONFLICT` 409, `RATE_LIMITED` 429, `INTERNAL` 500.

## Sudah ada

| Metode | Alamat | Jawaban |
|---|---|---|
| GET | `/health` | `{ "status": "ok", "service": "gandengin-backend" }` |

## Direncanakan

Bentuk datanya belum diputuskan: pencarian program, proposal, persetujuan, naskah, dan sambungan akun.
