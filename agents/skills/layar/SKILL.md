---
name: layar
description: Merancang atau mengubah tampilan layar aplikasi, dari berkas desain sampai kode Flutter yang lolos di layar kecil dan huruf besar.
---

# Layar

Mulai dari satu pertanyaan: keputusan apa yang dibuat pengguna di layar ini? Jawabannya menjadi yang paling besar. Tabelnya ada di bagian Layar pada `docs/design/ARAH_DESAIN.md`.

## Desain

Berkas `design/gandengin-ui.figcraft` dibangun dari `design/sumber/layar.py`, yaitu HTML yang diukur lewat Chrome lalu diubah menjadi lapisan asli.

```bash
python design/sumber/bangun.py   # melaporkan teks yang melebihi tempatnya
python design/sumber/render.py   # gambar tiap papan ke design/render
```

Menjalankan skrip menimpa perubahan yang dibuat langsung di FigCraft. Pilih salah satu cara, dan beri tahu tim.

## Kode

- Warna hanya dari `context.colors`, huruf dari `context.text`. Tidak ada kode warna di folder fitur.
- Jarak kelipatan 4, tepi layar 20. Sudut 14 untuk isian dan tombol, 20 untuk kartu, 28 untuk lembar bawah.
- Jingga (`action`) hanya untuk hal yang menunggu keputusan pengguna. Teks di atasnya memakai `onAction`, bukan putih.
- Data dimuat lewat `LiveQuery`. Kosong dan gagal lewat `StateView`, dengan satu langkah berikutnya.
- Tombol utama di `BottomActions`, supaya terjangkau ibu jari dan tidak tertimpa navigasi HP.
- Pakai bahan di `core/widgets/pieces.dart` (`Tag`, `LabeledField`, `Note`) sebelum membuat yang baru.

Setelah mengubah warna, jalankan `python agents/tools/kontras.py`. Semua pasangan harus 4,5 : 1.

## Memeriksa

```bash
cd frontend && flutter test tool/layar && cd ..
python agents/tools/lembar.py frontend/build/layar/light --ke frontend/build
python agents/tools/lembar.py frontend/build/layar/dark --ke frontend/build/gelap
```

- [ ] Terang dan gelap
- [ ] Lebar 320 dengan huruf besar, lewat tes "tetap rapi di layar kecil dengan huruf besar"
- [ ] Memuat, kosong, gagal, dan tanpa internet
- [ ] Keyboard terbuka: tombol tetap terlihat, dan keyboard menutup setelah dikirim
- [ ] Sentuhan paling kecil 48 x 48
- [ ] Teks panjang dan nama program asing yang panjang
- [ ] Pembaca layar menyebut ikon dan gambar yang punya arti
