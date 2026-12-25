# Pembagian tugas

Diperbarui 25 Desember 2026. Tanggal masih usulan sampai disepakati tim.

| Anggota | Peran utama | Ikut membantu |
|---|---|---|
| @Sadamdi | Seluruh backend dan agent, ketua | Frontend |
| @faturrahman82 | Frontend Flutter, alur utama | Uji APK dan video |
| @addid-cloud | Frontend Flutter, tema dan layar pendukung | Desain grafis |
| @imshinye | Desain grafis: Figma, logo, poster | Wawancara dan proposal |

Backend dipegang satu orang, jadi tugas nonkode dibagi ke anggota lain. Frontend memakai server tiruan sejak hari pertama dan tidak perlu menunggu backend.

## @Sadamdi: backend

- [x] 25 Des: [pilihan teknologi](../TECH_STACK.md) disahkan, login dan database berjalan, server aktif di internet
- [ ] 27 Des: baca [rancangan agent](../AGENT.md) dan kodenya sampai bisa menjelaskan tiap penjaga tanpa membuka catatan
- [x] 28 Des: agent mencari program lewat registri MCP dan menjelaskan pilihannya
- [x] 29 Des: agent menyusun proposal dan draf email dari data program
- [x] 30 Des: gerbang persetujuan dan pengiriman mode demo berjalan
- [ ] 30 Des: putuskan perlu akun email asli atau cukup mode demo
- [ ] 30 Des: tambah minimal 10 naskah nyata ke `eval:claims`
- [x] 1 Jan: agent menyusun naskah dan menandai klaim berisiko
- [ ] 2 Jan: bantu [AI lokal](../AI_LOKAL.md) kalau alur utama sudah selesai
- [ ] 4 Jan: tim sudah terdaftar dan Rp79.000 sudah dibayar
- [ ] 6 Jan siang: kumpulkan semua karya

Urutan pengurangan jika terlambat: AI lokal, lalu video sederhana, lalu sambungan email sungguhan (pakai mode demo), lalu penyusunan naskah oleh AI (cek klaim tetap ada). Gerbang persetujuan tidak boleh dikurangi.

## @faturrahman82: alur utama aplikasi

- [ ] 26 Des: Cari produk dan Detail program berjalan dengan server tiruan
- [ ] 28 Des: Proposal dan email berjalan dengan server tiruan
- [ ] 30 Des: Persetujuan berjalan, termasuk saat isi berubah setelah diajukan
- [ ] 1 Jan: semua layar di atas tersambung ke server asli
- [ ] 27 Des: coba unduh dan jalankan satu model ringan di HP sungguhan, maksimal tiga jam ([langkah](../AI_LOKAL.md#uji-kelayakan))
- [ ] 2 Jan: tombol "Rapikan tanpa internet" di Studio, kalau uji 27 Des lolos
- [ ] 3 Jan: APK diuji di HP sungguhan
- [ ] 5 Jan: APK rilis bertanda tangan ada di GitHub Releases
- [ ] 5 Jan: rekam video demo 90 detik sampai 3 menit

## @addid-cloud: tema dan layar pendukung

- [ ] 26 Des: login dan Beranda berjalan dengan server tiruan
- [ ] 28 Des: tema Flutter mengikuti warna, huruf, dan jarak dari Figma
- [ ] 30 Des: Studio konten berjalan dengan server tiruan
- [ ] 1 Jan: Riwayat agent dan Akun terhubung selesai, lalu tersambung ke server asli
- [ ] 2 Jan: keadaan kosong, memuat, dan gagal seragam di semua layar
- [ ] 5 Jan: edit video demo

## @imshinye: desain grafis

- [ ] 26 Des: gaya visual dan layar Cari produk selesai di Figma, supaya frontend bisa mulai
- [ ] 28 Des: 6 layar prioritas 1 selesai
- [ ] 31 Des: 2 layar prioritas 2, logo, dan ikon selesai
- [ ] 3 Jan: 3-6 tangkapan layar untuk lampiran proposal
- [ ] 4 Jan: proposal digabung dan diformat sesuai guidebook
- [ ] 5 Jan: poster 1080 x 1350 piksel dengan QR Code

Bahannya ada di [brief desain](../design/DESIGN_BRIEF.md) dan [referensi UI/UX](../design/UI_UX_REFERENCES.md).

## Dikerjakan bersama

| Tanggal | Kegiatan | Penanggung jawab |
|---|---|---|
| 25 Des | Sepakati peran, batas fitur, dan kontrak API | @Sadamdi |
| 27 Des | Wawancara 2-3 afiliator dengan [pertanyaan ini](../product/BRAINSTORMING.md#pertanyaan-wawancara), catat tanpa nama dan kontak | @imshinye dan @addid-cloud |
| 31 Des | Coba alur utama dari awal sampai akhir, lalu putuskan video sederhana jadi atau tidak | @Sadamdi |
| 2-3 Jan | Tiap anggota menulis bagian proposal tentang pekerjaannya | @imshinye |
| 3 Jan | Bekukan fitur, setelah itu hanya perbaikan | @Sadamdi |
| 5 Jan | Isi Surat Orisinalitas dan [catatan pemakaian AI](../AI_DISCLOSURE.md) | @Sadamdi |

Jika lolos final, tiap anggota harus bisa menjelaskan bagiannya sendiri. Penguasaan teknis bernilai 25 dari 100.

## Cara kerja

1. Satu tugas satu cabang, lalu buka PR kecil.
2. @faturrahman82 dan @addid-cloud saling memeriksa PR frontend. PR backend diperiksa @addid-cloud.
3. Perubahan kontrak API dikabarkan ke grup sebelum digabung.
4. Tulis kabar singkat di grup tiap malam: yang selesai, yang dikerjakan besok, dan yang menghambat.
5. Kalau terhambat lebih dari dua jam, langsung minta bantuan.
