---
name: web
description: Mengubah halaman produk dan gerbang API publik di deploy/gateway.
---

# Halaman web dan gerbang

`deploy/gateway/` berisi dua hal yang dipasang bersama:

| Bagian | Berkas | Tugas |
|---|---|---|
| Halaman produk | `index.html`, `gaya.css`, `geser.js` | HTML biasa tanpa kerangka kerja dan tanpa langkah build |
| Gerbang API | `api/gateway.js` | Meneruskan `/api/*` ke server, yang alamat aslinya dibaca dari database |

## Halaman

- Isinya mengikuti yang ada di aplikasi versi terbit. Jangan memajang fitur yang belum jadi.
- Gambar layar diambil dari potret aplikasi, lalu disimpan sebagai WebP dengan `width` dan `height` tertulis.
- Tombol unduh menuju `releases/latest`, jadi tidak perlu diubah tiap rilis.
- Huruf disimpan sendiri sebagai WOFF2. Tidak ada huruf, skrip, atau pelacak dari luar.
- Contoh geser di halaman harus berperilaku sama dengan aplikasi: dilepas sebelum sampai, kaitnya kembali.
- Gerak mati kalau `prefers-reduced-motion` aktif.

Periksa di lebar 390, 768, dan 1440: tidak bisa digeser ke samping, semua tautan hidup, bisa dipakai dengan papan ketik, dan konsol bersih.

## Gerbang

- Permintaan tulis tidak dikirim dua kali ke server yang sama, supaya tidak tercatat ganda.
- Alamat IP pengguna diteruskan, karena dipakai untuk batas laju. Tajuk `x-forwarded-*` dari pengguna dibuang.
- Akun databasenya hanya bisa membaca satu tabel, `service_addresses`.
- Alamat server tidak boleh muncul di jawaban, pesan galat, atau halaman.

Setelah dipasang, uji lewat alamat publik:

```bash
node agents/tools/uji_server.mjs <alamat publik>/api/v1
```
