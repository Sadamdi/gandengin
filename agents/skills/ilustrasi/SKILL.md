---
name: ilustrasi
description: Membuat ilustrasi 3D dua nada Gandengin dengan Blender lewat skrip, dari bentuk dasar sampai terpasang di aplikasi.
---

# Ilustrasi

Ke-18 gambar dibangun dari kode, tanpa model atau tekstur dari luar. Karena itu semuanya terlihat satu dunia dan bisa dirender ulang kapan saja.

| Berkas di `design/ilustrasi/` | Isi |
|---|---|
| `alat.py` | Warna, bahan dua nada, bentuk dasar, cahaya, dan kamera |
| `benda.py` | Satu fungsi per benda: wajan, kaleng kerupuk, lampu cincin |
| `bangun.py` | Susunan benda per gambar, ukuran, dan sudut kamera |
| `pasang.py` | Mengecilkan ke WebP dan memasang ke aplikasi |

## Membuat gambar baru

1. Pilih benda dari dunia afiliator, dan tulis artinya dalam satu kalimat. Contoh: kabel yang belum bergandengan untuk "tidak ada internet".
2. Tulis bendanya di `benda.py` dari bentuk dasar. Alas selalu di z = 0.

   | Bentuk | Untuk |
   |---|---|
   | `kotak` | Kardus, buku, meja |
   | `tabung`, `putaran` | Botol, panci, kaleng. `putaran` memakai profil (jari-jari, tinggi) |
   | `bola`, `donat` | Buah, cincin, gagang |
   | `pipa` | Kabel, tangkai, tali. Titiknya bisa dari `lengkung` |
   | `lempeng`, `bulat` | Kertas, label, layar |
   | `tulisan` | Huruf timbul dengan huruf merek |

3. Letakkan benda utuh dengan `with Tempat(x, y, z, putar=..., skala=...):`.
4. Susun di `bangun.py`, lalu tambahkan ke `SEMUA` beserta ukuran dan kameranya (`putar`, `tunduk`, `isi`).
5. Render satu gambar dulu:

   ```bash
   blender --factory-startup --background --python design/ilustrasi/bangun.py -- hasil namanya
   ```

6. Lihat gambarnya, perbaiki, ulangi. Biasanya butuh beberapa putaran untuk sudut dan jarak antar benda.
7. `python design/ilustrasi/pasang.py hasil`. Folder itu hanya boleh berisi gambar yang memang mau dipasang.
8. Tambahkan namanya di `enum Art` pada `core/widgets/art.dart`. Untuk kategori produk, isi juga kata kuncinya di `_words`.
9. Potret layarnya di tema terang dan gelap dengan `flutter test tool/layar`.

## Aturan rupa

- Dua nada: warna penuh dan satu warna bayangan yang condong ke hijau tua. `bahan('kaleng*')` menambah kilap, `bahan('nyala!')` menyala tanpa bayangan.
- Cahaya satu, dari kiri atas. Kamera tanpa perspektif.
- Warna hanya dari `WARNA` di `alat.py`. Jingga aplikasi tidak dipakai, karena berarti "menunggu keputusanmu".
- Bentuk cincin dari logo boleh berulang di benda yang wajar, misalnya lampu cincin dan kaca pembesar.
- Tidak ada orang, merek asli, atau tulisan yang harus dibaca pengguna.
- Benda tua harus berdiri di atas warna panggung (`ProductStage`), supaya tetap terlihat di tema gelap.

## Kalau hasilnya aneh

| Gejala | Sebabnya |
|---|---|
| Bercak hitam di permukaan | Arah sisi terbalik, atau dua benda menempati tempat yang sama |
| Tepi bersegi | Naikkan `n` di `putaran`, atau `sudut` di `pasang` |
| Benda terpotong | Kecilkan `isi` di pengaturan kamera |
| Terlihat seperti plastik mengilap | Terlalu banyak bahan `*` |
| Semua serba hijau | Tambahkan satu benda kunyit, bata, atau kaleng sebagai pusat perhatian |
