---
name: aset
description: Pintu masuk semua pekerjaan gambar. Menunjukkan sumber, perintah, dan panduan untuk tiap jenis aset.
---

# Aset

Semua gambar punya sumber di `design/`. Ubah sumbernya, lalu bangun ulang. Jangan menyunting hasilnya langsung, dan jangan memakai gambar dari internet atau pembuat gambar AI.

Baca `docs/design/ARAH_DESAIN.md` dulu. Satu ide mengikat semuanya: cincin adalah agent, kait adalah pengguna.

| Yang dibuat | Sumber | Perintah | Panduan |
|---|---|---|---|
| Logo, maskot, ikon aplikasi | `design/sumber/gambar.py` | `python design/sumber/aset.py` | [maskot](../maskot/SKILL.md) |
| Ilustrasi 3D | `design/ilustrasi/` | `blender ... bangun.py` | [ilustrasi](../ilustrasi/SKILL.md) |
| Gerak di aplikasi | `frontend/lib/core/widgets/` | `flutter test tool/rekam` | [animasi](../animasi/SKILL.md) |
| Layar desain dan prototipe | `design/sumber/layar.py` | `python design/sumber/bangun.py` | [layar](../layar/SKILL.md) |
| Poster produk | `design/sumber/poster.py` | `python design/sumber/poster.py layar.png` | Di bawah |
| Film dan video demo | `design/video/` | `python design/video/rangkai.py` | [video](../video/SKILL.md) |
| Musik dan bunyi | `design/video/musik.py` | Dipanggil oleh film | [video](../video/SKILL.md) |
| Gambar di halaman web | `deploy/gateway/gambar/` | Disalin dari hasil di atas | [web](../web/SKILL.md) |

Daftar lengkap aset dan tempat pakainya ada di [katalog aset](../../knowledge/aset.md).

## Poster

Ukuran 1080 x 1350, dirender lewat Chrome. Satu kalimat besar, satu gambar layar asli, dan QR ke halaman unduhan. Coba QR-nya dengan HP dari jarak baca poster, karena QR yang terlalu rapat sulit dipindai.

## Ikon antarmuka

Pakai Material Icons gaya rounded dari Flutter. Untuk desain, SVG-nya ada di `design/ikon`. Ikon tanpa teks harus punya `tooltip` atau label untuk pembaca layar.

## Supaya tidak terlihat generik

- Setiap gambar menunjukkan benda dari dunia afiliator, bukan bentuk abstrak.
- Tidak ada gradasi ungu biru, kaca buram, kilau, emoji, atau orang tanpa wajah.
- Satu hal menonjol per layar. Hiasan tanpa fungsi dihapus.
- Kalau logonya ditukar dan gambarnya cocok untuk aplikasi lain, ulangi.

Aset atau huruf dari luar dicatat di `docs/ATTRIBUTIONS.md`.
