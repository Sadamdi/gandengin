---
name: kontrak-data
description: Mengubah kontrak API, tabel database, atau kueri, tanpa merusak aplikasi versi lama yang masih terpasang.
---

# Kontrak dan data

## Kontrak API

`backend/src/contract/` adalah sumber tunggal. Tes memanggil setiap endpoint dan mencocokkan jawabannya dengan skema di sini.

1. Ubah `schemas.ts` dan `endpoints.ts`.
2. `pnpm contract` membuat ulang `docs/openapi.json`.
3. Perbarui `docs/API_CONTRACT.md`.
4. Isi juga server tiruan di `backend/src/mock/`, supaya frontend bisa bekerja tanpa database.

**APK lama masih dipakai orang.** Kolom jawaban boleh ditambah, tidak boleh dihapus atau diganti artinya. Kolom permintaan yang baru harus punya nilai bawaan.

Bentuk jawabannya `{ success, data }` atau `{ success, error: { code, message } }`. Pesan galat ditulis untuk pengguna. Rincian teknis hanya masuk log.

## Tabel

- Rancangannya di `docs/DATABASE.md`. Perbarui diagramnya kalau tabel berubah.
- Perubahan ditulis sebagai berkas baru di `backend/db/migrations/`, bernomor urut. Berkas yang sudah dijalankan tidak diubah lagi.
- Semua migrasi yang tertunda berjalan dalam satu transaksi: berhasil semua atau batal semua.
- Migrasi harus cocok dengan server versi lama, karena dijalankan sebelum kode barunya dipasang.
- Id dibuat dengan `newId('awalan')`, misalnya `apv_...`.

## Kueri

- Nilai selalu lewat parameter `$1`, tidak pernah digabung ke teks SQL.
- Data pengguna selalu disaring dengan id pemiliknya, di kueri yang sama. Milik orang lain dijawab `NOT_FOUND`.
- Beberapa perubahan yang harus terjadi bersama dibungkus `transaction`. Kunci barisnya dengan urutan yang sama di mana-mana: proposal dulu, lalu persetujuan.
- Yang tidak boleh terjadi dua kali dijaga oleh database, bukan oleh pemeriksaan di kode saja.

## Aplikasi

Repository yang mengubah data memanggil `DataChanges.announce()`. `LiveQuery` di layar lain memuat ulang sendiri.

## Menguji

- `pnpm check` menjalankan tes kontrak dengan server tiruan.
- Tes database berjalan di CI, atau di laptop kalau `TEST_DATABASE_URL` diisi. Jangan mengarahkannya ke database produksi.
- Setelah dipasang: `node agents/tools/uji_server.mjs <alamat>/api/v1`.
