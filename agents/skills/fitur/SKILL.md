---
name: fitur
description: Menambah atau mengubah fitur di aplikasi atau server. Pakai sebelum menulis kode fitur.
---

# Fitur

1. Cocokkan dengan `docs/product/BRIEF.md`. Di luar batas fitur, tanya ketua dulu.
2. Ikuti `docs/TEMPLATE_FITUR.md`. Salin pola pencarian program, lalu ganti isinya.
3. Kontrak dulu: `backend/src/contract/`, `pnpm contract`, `docs/API_CONTRACT.md`. Baru modul server, tes, lalu aplikasi.
4. Tabel atau kolom baru hanya kalau yang ada tidak cukup. Migrasinya berkas baru di folder migrasi, dan tidak mengubah berkas lama.
5. Setiap query data pengguna membawa id pemiliknya. Milik orang lain dijawab 404, seolah tidak ada.

Rinciannya ada di [kontrak-data](../kontrak-data/SKILL.md) dan [layar](../layar/SKILL.md).

## Fitur yang memakai agent

Baca [agent-ai](../agent-ai/SKILL.md) dulu. Ringkasnya:

- Model tidak pernah menulis langsung ke database. Ia memanggil tool, lalu server memeriksa isinya.
- Tolak dengan `ToolRejection` dan pesan yang bisa diperbaiki model. Pola yang sudah ada: angka tanpa sumber, program yang belum dibuka, kutipan yang tidak persis, dan tulisan yang belum selesai.
- Tool yang berdampak keluar tidak boleh ada di daftar tool model. Lewatkan ke halaman izin.
- Tampilkan langkahnya: apa yang dibaca, tool apa, dan hasilnya.
- Uji ke model sungguhan beberapa kali, bukan hanya tiruan. Hasil model berubah-ubah.

## Layar

- Warna, huruf, gerak, dan arti jingga ada di `docs/design/ARAH_DESAIN.md`. Jingga hanya untuk hal yang menunggu keputusan pengguna.
- Setiap layar data punya keadaan memuat, kosong, gagal, dan tanpa internet, dengan satu langkah berikutnya.
- `Swap` butuh `key` berbeda untuk isi yang berbeda. Tanpa itu isi lama langsung hilang. Gerak lainnya ada di [animasi](../animasi/SKILL.md).
- Gerak mati kalau pengaturan hapus animasi di HP aktif.

Lanjutkan ke [uji](../uji/SKILL.md).
