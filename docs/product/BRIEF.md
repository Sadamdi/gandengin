# Ringkasan produk

Usulan awal untuk dibahas tim. Yang sudah jadi ada di [rencana versi 0.2](RENCANA_APLIKASI.md).

## Masalah

Afiliator mengurus banyak pekerjaan sendiri dari HP: mencari produk, menawarkan kerja sama, menulis naskah, mengedit video, dan menjaga konten tidak melanggar aturan.

Bukti yang sudah ada:

- Komisi beberapa afiliator ditangguhkan sampai 30 hari setelah dinilai melanggar ([CNBC Indonesia, 7 Juli 2026](https://www.cnbcindonesia.com/tech/20260707152842-37-748834/nasib-afiliator-tiktok-shop-komisi-dibekukan-perkara-gratis-ongkir)). Seorang afiliator menaksir potensi kerugian sekitar Rp12 juta ([Qoo Media](https://tech.qoo10.co.id/492464/komisi-afiliator-tiktok-shop-dibekukan-30-hari-cuma-gara-gara-soal-gratis-ongkir/)).
- Aturan potongannya membingungkan. TikTok mengumumkan pungutan PPh Pasal 22 sebesar 0,5 persen mulai 1 Januari 2027 ([CNN Indonesia, 22 Desember 2026](https://www.cnnindonesia.com/ekonomi/20261222154949-532-1441903/komisi-afiliasi-kreator-tiktok-dipotong-pajak-05-persen-mulai-2027)), sedangkan DJP menyatakan komisi afiliator bukan objek pungutan itu ([DDTC News](https://news.ddtc.co.id/berita/nasional/1825105/djp-komisi-afiliasi-marketplace-bukan-objek-pph-pasal-22)). Karena itu aplikasi mencatat potongan yang benar-benar terjadi dan tidak menghitung pajak sendiri.

Beban mencari produk, membuat proposal, dan mengedit masih dugaan. Butuh wawancara.

## Pengguna utama

Afiliator pemula sampai menengah di Indonesia yang bekerja sendiri dari HP Android.

## Alur utama

```text
Pilih niche
  -> agent mencari program dan membandingkan komisi serta syaratnya
  -> pengguna memilih satu
  -> agent menyusun proposal dan draf email
  -> PENGGUNA MENYETUJUI -> email terkirim
  -> agent menyusun naskah dan memeriksa klaim berisiko
  -> PENGGUNA MENYETUJUI -> video sederhana dirender
```

## Fitur versi lomba

Guidebook meminta 3 sampai 5 fitur utama.

| Prioritas | Fitur | Yang harus terlihat saat demo |
|---|---|---|
| P0 | Cari program | Agent memanggil tool pencarian dan menjelaskan alasan pilihannya |
| P0 | Rancang proposal | Proposal memakai data program, tanpa angka karangan |
| P0 | Kirim email | Email hanya terkirim setelah disetujui, dan perubahan isi membatalkan persetujuan lama |
| P0 | Naskah dan cek klaim | Kalimat berisiko ditandai bersama aturan rujukannya |
| P1 | Rekam sambil membaca | Naskah bergulir di atas gambar kamera, videonya masuk galeri HP |
| P1 | Catatan komisi | Yang cair, ditahan, dan terpotong terlihat per bulan. Komisi yang ditahan bisa dibuatkan surat banding |
| P1 | Caption dan jadwal | Caption dari naskah langsung diperiksa, dan HP mengingatkan saat waktunya tayang |

Jika sampai 31 Desember empat fitur P0 belum tersambung, keluarkan P1 dari cakupan.

## Tidak masuk versi lomba

- Mengendalikan aplikasi lain lewat layar HP.
- Mengunggah otomatis ke TikTok atau Shopee.
- Video yang seluruhnya dibuat AI.
- Model lokal di HP. Bisa dicoba setelah alur utama stabil.

## Pembeda

| Produk | Yang sudah dilakukan | Peluang kita |
|---|---|---|
| [Reach](https://reach-creator-hub.pages.dev/) | Jadwal, catatan komisi, ide konten untuk afiliator Indonesia | Agent menjalankan pekerjaan, bukan hanya mencatat |
| [Content Lab](https://github.com/Affitor/content-lab) | Pilih program lalu buat teks promosi | Berlanjut ke proposal, email, dan persetujuan |
| [Crevideo Reach](https://github.com/crevideo/crevideo-reach) | Membantu penjual mencari afiliator | Kita berada di pihak afiliator |
| [BanProof AI](https://www.getapp.com/all-software/a/banproof-ai/) | Memeriksa naskah dan video | Pemeriksaan menjadi bagian dari alur berbahasa Indonesia |

Penilaian ini dari halaman publik, bukan dari mencoba produknya. Jangan menulis "belum ada yang sama" di proposal.

## Ukuran keberhasilan

Tentukan angkanya setelah wawancara, lalu ukur sungguhan: waktu dari memilih produk sampai draf siap, jumlah kalimat berisiko yang tertangkap dari set uji, dan jumlah aksi keluar tanpa persetujuan (harus nol).
