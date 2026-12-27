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

`film.html` dan `film.js` mengatur adegan, `potongan.json` memilih bingkai, dan `musik.py` membuat musik dari gelombang sinus. Karena musiknya buatan sendiri, tidak ada lisensi lagu.

## Video demo

Bukti bahwa aplikasinya jalan. Satu rekaman dari awal sampai akhir, kecepatan asli, dengan APK yang sama seperti di halaman rilis.

1. **Naskah.** Satu cerita utuh: tujuan pengguna, agent bekerja dan tool-nya terlihat, kalimat berisiko ketahuan, draf email, lalu izin manusia. Cocokkan dengan syarat di [lomba](../lomba/SKILL.md).
2. **Latihan** per bagian lewat `adb`. Catat letak tombol dan lama tiap tugas agent.
3. **Siapkan** data bersih dan akun contoh sebelum merekam.
4. **Rekam** sekali jalan:

   ```bash
   scrcpy -s emulator-5580 --no-window --no-audio --record=mentah.mkv --max-size=1600 --video-bit-rate=12M --max-fps=30
   ```

   Tunggu layar berikutnya dari warna pikselnya, bukan jeda tetap. Kalau gagal, ulangi seluruh rekaman.
5. **Bingkai** 1920 x 1080: HP di kanan, judul dan penjelasan di kiri, penunjuk waktu, dan nama tool yang dipanggil. Kamera boleh mendekat.
6. **Waktu teks** dibaca dari gambar rekaman satu bingkai per detik. Waktu di skrip bisa meleset beberapa detik dari layarnya.
7. **Periksa per bingkai:** layar hitam, teks terpotong, data pribadi, durasi, dan jumlah bingkai.
8. Setiap klaim di teks dicocokkan dengan kode. Tulis juga yang belum asli, misalnya email simulasi dan emulator.

Error yang ikut terekam tidak boleh ditutupi. Perbaiki aplikasinya, lalu rekam ulang.
