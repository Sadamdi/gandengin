---
name: video
description: Membuat film promosi dari layar aplikasi, atau video demo satu rekaman tanpa potongan.
---

# Video

Keduanya berbeda tujuan dan tidak bisa saling menggantikan.

## Film promosi

Dirangkai dari layar asli per bingkai. Boleh dipotong dan dipercepat.

```bash
cd frontend && flutter test tool/rekam && cd ..
python design/video/rangkai.py lebar --cuplikan 3 12 20   # periksa dulu
python design/video/rangkai.py
```

| Berkas di `design/video/` | Isi |
|---|---|
| `film.html`, `film.js` | Adegan. `gambar(t)` selalu menghasilkan gambar yang sama untuk detik yang sama, jadi bisa dirender terpisah lalu disambung |
| `potongan.json` | Pasangan detik film dan nomor bingkai rekaman. Bagian menunggu dipercepat di sini |
| `musik.py` | Musik dan bunyi dari gelombang sinus dan derau, jadi tidak ada lisensi lagu |
| `poster.js` | Poster bergerak |
| `rangkai.py` | Memotret tiap bingkai lewat Chrome, lalu menyambungnya dengan ffmpeg |

Menyusun adegan:

1. Tulis satu kalimat per adegan, paling banyak empat kata per baris. Penonton menonton tanpa suara.
2. Lima detik pertama menyebut masalah penonton, bukan nama produk.
3. Latar berganti lewat lingkaran yang membesar dari titik yang punya arti, misalnya cincin tempat kait mengunci.
4. Bunyi kunci jatuh tepat di bingkai kaitnya mengunci. Waktunya dipakai bersama oleh `film.js` dan `musik.py`.
5. Periksa tiga ukuran: tegak 1080 x 1920, lebar 1920 x 1080, dan poster 1080 x 1350.

Tanpa alat di laptop, jalankan proses `Film promo` di tab Actions.

## Video demo

Bukti bahwa aplikasinya jalan. Satu rekaman dari awal sampai akhir, kecepatan asli, dengan APK yang sama seperti di halaman rilis. Skripnya di `design/video/demo/`.

1. **Naskah.** Satu cerita utuh: tujuan pengguna, agent bekerja dan tool-nya terlihat, kalimat berisiko ketahuan, draf email, lalu izin manusia. Cocokkan dengan syarat di [lomba](../lomba/SKILL.md).
2. **Emulator** 1080 x 2280 dengan 8 inti dan 6 GB, lihat [uji](../uji/SKILL.md). Pasang APK rilis.
3. **Siapkan, latihan, lalu rekam:**

   ```bash
   python design/video/demo/ambil.py siap
   python design/video/demo/ambil.py latihan
   python design/video/demo/ambil.py siap
   python design/video/demo/ambil.py rekam
   ```

   Skrip menunggu warna layar berikutnya, bukan jeda tetap. Kalau berhenti, lihat `gagal.png` dulu: bisa jadi aplikasinya yang salah. Setelah itu ulangi seluruh rekaman. Tutup pekerjaan berat lain, karena rekaman dibatasi 190 detik.
4. **Betulkan waktu teks.** Susun rekamannya satu gambar per detik, lalu isi `waktu.json` dari yang terlihat. Waktu dari skrip bisa meleset beberapa detik.

   ```bash
   python agents/tools/lembar.py frontend/build/demo/mentah.mkv --tiap 1 --ke frontend/build/demo
   ```
5. **Teks dan kamera** diatur di `panel.py`. Setiap klaim dicocokkan dengan kode. Tulis juga yang belum asli, misalnya email simulasi dan emulator. Ganti `VERSI`.
6. **Rangkai.** Beberapa cuplikan dulu, baru seluruhnya:

   ```bash
   python design/video/demo/rangkai.py --cuplikan 3 40 120
   python design/video/demo/rangkai.py
   ```
7. **Periksa per bingkai:** layar hitam, teks terpotong, data pribadi, durasi, dan jumlah bingkai.
8. **Versi kecil** untuk layanan yang membatasi ukuran berkas: ulangi dengan `-crf 26 -tune animation`, lalu bandingkan mutunya.
9. **Terbitkan** `demo.mp4` dan `mentah.mkv` di rilis versi yang sama, lalu simpan `acara.json` dan `waktu.json` ke `design/video/demo/rekaman/`. Dengan tiga berkas itu video bisa dirangkai ulang tanpa merekam lagi.

Naskah lengkapnya di [VIDEO_DEMO.md](../../../docs/lomba/VIDEO_DEMO.md). Error yang ikut terekam tidak boleh ditutupi. Perbaiki aplikasinya, lalu rekam ulang.
