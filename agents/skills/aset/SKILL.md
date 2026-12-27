---
name: aset
description: Membuat atau mengubah logo, maskot, ikon, ilustrasi, layar desain, dan poster Gandengin.
---

# Aset

Semua gambar punya sumber di `design/`. Ubah sumbernya, lalu bangun ulang. Jangan menyunting hasilnya langsung, dan jangan memakai gambar dari internet atau pembuat gambar AI.

Baca `docs/design/ARAH_DESAIN.md` dulu. Satu ide mengikat semuanya: cincin adalah agent, kait adalah pengguna.

| Yang dibuat | Sumber | Perintah |
|---|---|---|
| Logo, maskot, ikon aplikasi | `design/sumber/gambar.py` | `python design/sumber/aset.py` |
| 18 ilustrasi | `design/ilustrasi/benda.py` dan `bangun.py` | Lihat di bawah |
| Layar desain dan prototipe | `design/sumber/layar.py` | `python design/sumber/bangun.py`, lalu `render.py` |
| Poster produk | `design/sumber/poster.py` | `python design/sumber/poster.py layar.png` |
| Film dan poster bergerak | `design/video/` | Lihat [video](../video/SKILL.md) |

## Ilustrasi

```bash
blender --factory-startup --background --python design/ilustrasi/bangun.py -- hasil dapur surat
python design/ilustrasi/pasang.py hasil
```

Tanpa nama, semua gambar dirender. Coba satu dulu.

1. Bentuk dasar dan bahan dua nada ada di `alat.py`, benda di `benda.py`, susunan dan kamera di `bangun.py`.
2. Cahaya satu, dari kiri atas. Tanpa pantulan mengilap, supaya terlihat seperti cetak sablon.
3. Jangan memakai jingga. Kuning kunyit, merah bata, biru kaleng, dan hijau boleh.
4. Lihat hasil rendernya, lalu lihat lagi pada ukuran di aplikasi, terang dan gelap.
5. Gambar baru dimuat lewat `core/widgets/art.dart`.

## Ikon antarmuka

Pakai Material Icons gaya rounded dari Flutter. Untuk desain, SVG-nya ada di `design/ikon`.

## Supaya tidak terlihat generik

- Setiap gambar menunjukkan benda dari dunia afiliator, bukan bentuk abstrak.
- Tidak ada gradasi ungu biru, kaca buram, kilau, emoji, atau orang tanpa wajah.
- Satu hal menonjol per layar. Hiasan tanpa fungsi dihapus.
- Kalau logonya ditukar dan gambarnya cocok untuk aplikasi lain, ulangi.

Aset atau huruf dari luar dicatat di `docs/ATTRIBUTIONS.md`.
