# Desain Gandengin

Alasan tiap pilihan ada di [arah desain](../docs/design/ARAH_DESAIN.md).

| Berkas | Isi |
|---|---|
| `gandengin-ui.figcraft` | Berkas desain: fondasi, 23 layar terang dan gelap per alur, dan prototipe yang bisa diklik |
| `render/` | Gambar tiap papan, untuk dilihat tanpa FigCraft |
| `poster/` | Rancangan poster 1080 x 1350 dengan QR ke halaman unduhan |
| `video/` | Penyusun film promo dan poster bergerak. Hasilnya ada di halaman rilis |
| `aset/` | Logo, ikon, dan maskot dalam SVG |
| `ikon/` | Ikon antarmuka (Material Icons, gaya rounded) |
| `sumber/` | Skrip yang membangun semuanya |

[FigCraft](https://github.com/storytold/figcraft) adalah aplikasi desain sumber terbuka. Jalankan `pasang-huruf.ps1` sekali supaya hurufnya tampil benar, lalu buka berkasnya.

## Mengubah desain

Layar bisa diubah langsung di FigCraft. Kalau mengubahnya lewat skrip, jalankan:

```powershell
pip install playwright
python design/sumber/bangun.py
python design/sumber/render.py
```

Pilih salah satu cara. Menjalankan skrip menimpa perubahan yang dibuat di FigCraft.

Poster dibuat dari satu tangkapan layar halaman persetujuan: `python design/sumber/poster.py layar.png` (perlu `pip install segno`).

Film promo dan poster bergerak disusun dari layar aplikasi yang asli, dengan data contoh:

```powershell
cd frontend; flutter test tool/rekam; cd ..
python design/video/rangkai.py
```

Tanpa memasang apa pun, jalankan "Film promo" di tab Actions lalu unduh hasilnya dari sana. Di komputer sendiri perlu `ffmpeg` dan `pip install playwright segno numpy`. Musiknya dibuat oleh `musik.py`, jadi tidak memakai rekaman orang lain.

Semua nama, brand, dan email di layar fiktif.
