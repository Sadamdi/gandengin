# Pembagian tugas

Usulan 24 Desember 2026. Peran disusun dari proyek publik tiap anggota, jadi boleh ditukar. Sepakati paling lambat 25 Desember, lalu ubah kalimat ini menjadi "Disetujui".

| Anggota | Peran utama | Cadangan untuk |
|---|---|---|
| @Sadamdi | Ketua, agent dan persetujuan | Server |
| @faturrahman82 | Aplikasi Flutter | Desain |
| @addid-cloud | Server: proposal, email, cek klaim | Aplikasi |
| @imshinye | Desain, wawancara, poster | Proposal dan video |

Cadangan mengambil alih jika pemegang utama berhalangan.

## @Sadamdi

- [ ] 25 Des: tetapkan model AI, database, dan tempat deploy
- [ ] 25 Des: tulis kontrak API bersama @faturrahman82 dan @addid-cloud
- [ ] 28 Des: agent bisa mencari program lewat MCP OpenAffiliate dan menjelaskan pilihannya
- [ ] 30 Des: gerbang persetujuan berjalan di server, termasuk membatalkan persetujuan jika isi berubah
- [ ] 31 Des: riwayat tool tersimpan dan bisa dibaca aplikasi
- [ ] 3 Jan: server aktif di internet
- [ ] 4 Jan: tim sudah terdaftar dan Rp79.000 sudah dibayar
- [ ] 6 Jan siang: kumpulkan semua karya

## @faturrahman82

- [ ] 26 Des: layar Cari produk berjalan dengan data contoh
- [ ] 28 Des: layar Cari produk dan Detail program tersambung ke server
- [ ] 30 Des: layar Proposal dan Persetujuan tersambung ke server
- [ ] 1 Jan: layar Studio dan Beranda selesai
- [ ] 2 Jan: desain dari Figma diterapkan, termasuk keadaan kosong, memuat, dan gagal
- [ ] 3 Jan: APK diuji di HP sungguhan
- [ ] 5 Jan: APK rilis bertanda tangan ada di GitHub Releases

Mulai dengan komponen Material bawaan. Jangan menunggu desain selesai.

## @addid-cloud

- [ ] 26 Des: data contoh program Indonesia siap, fiktif dan diberi label
- [ ] 28 Des: proposal dan draf email tersusun dari data program
- [ ] 30 Des: email terkirim lewat akun uji, hanya setelah disetujui
- [ ] 30 Des: mode demo tanpa akun Gmail siap dipakai juri
- [ ] 1 Jan: naskah dan cek klaim berisiko selesai, lengkap dengan aturan rujukannya
- [ ] 3 Jan: akun demo siap
- [ ] 4 Jan: semua bagian proposal digabung dan diformat sesuai guidebook

## @imshinye

- [ ] 26 Des: wawancara 2-3 afiliator, lalu catat hasilnya tanpa nama dan kontak
- [ ] 28 Des: 6 layar prioritas 1 dan gaya visual selesai di Figma
- [ ] 31 Des: 2 layar prioritas 2, logo, dan ikon selesai
- [ ] 3 Jan: 3-6 tangkapan layar untuk lampiran proposal
- [ ] 4 Jan: naskah video demo
- [ ] 5 Jan: poster 1080 x 1350 piksel dengan QR Code

Bahannya ada di [brief desain](../design/DESIGN_BRIEF.md), [referensi UI/UX](../design/UI_UX_REFERENCES.md), dan [pertanyaan wawancara](../product/BRAINSTORMING.md#pertanyaan-wawancara).

## Dikerjakan bersama

| Tanggal | Kegiatan | Penanggung jawab |
|---|---|---|
| 25 Des | Sepakati peran, batas fitur, dan kontrak API | @Sadamdi |
| 31 Des | Coba alur utama dari awal sampai akhir, lalu putuskan video sederhana jadi atau tidak | @Sadamdi |
| 3 Jan | Bekukan fitur, setelah itu hanya perbaikan | @Sadamdi |
| 2-4 Jan | Tiap anggota menulis bagian proposal tentang pekerjaannya | @addid-cloud |
| 5 Jan | Rekam video demo 90 detik sampai 3 menit | @faturrahman82 |
| 5 Jan | Tiap anggota mengisi Surat Orisinalitas dan catatan pemakaian AI | @Sadamdi |

Jika lolos final, tiap anggota harus bisa menjelaskan kodenya sendiri. Penguasaan teknis bernilai 25 dari 100.

## Cara kerja

1. Satu tugas satu cabang, lalu buka PR kecil. Jangan menunggu satu fitur besar selesai.
2. PR diperiksa satu anggota lain. @faturrahman82 dan @addid-cloud saling memeriksa. PR gerbang persetujuan diperiksa @addid-cloud.
3. Tulis kabar singkat di grup tiap malam: yang selesai, yang dikerjakan besok, dan yang menghambat.
4. Kalau terhambat lebih dari dua jam, langsung minta bantuan.
5. Tugas yang terlambat dua hari dibahas untuk dikecilkan atau dipindahkan.
