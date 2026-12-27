# Program yang dipakai

Untuk memeriksa semuanya sekaligus: `python agents/tools/periksa_alat.py`.

Versi terakhir diperiksa 27 Desember 2026. Yang bertanda * cukup untuk mengubah kode; sisanya hanya untuk pekerjaan tertentu.

| Alat | Versi | Dipakai untuk | Memeriksa |
|---|---|---|---|
| Flutter * | 3.47.8 | Aplikasi | `flutter --version` |
| Node.js * | 22 ke atas | Server | `node -v` |
| pnpm * | 10.33 | Pustaka server | `pnpm -v` |
| GitHub CLI * | terbaru | PR, CI, dan rilis | `gh auth status` |
| Android SDK dan emulator | API 30 dan 34 | Membangun dan menguji APK | `adb devices` |
| Blender | 5.2 | 18 ilustrasi aplikasi | `blender --version` |
| FigCraft | terbaru | Membuka dan mengekspor berkas desain | Isi `FIGCRAFT_CLI` kalau letaknya bukan bawaan |
| Python | 3.13 ke atas | Skrip desain, film, dan uji APK | `python -V` |
| playwright (Python) | terbaru | Mengukur layar, poster, dan bingkai film lewat Chrome | `pip install playwright` |
| resvg-py | terbaru | SVG menjadi ikon aplikasi | `pip install resvg-py` |
| segno | terbaru | QR di poster dan film | `pip install segno` |
| Pillow, numpy | terbaru | Mengecilkan gambar dan membuat musik | `pip install pillow numpy` |
| opencv-python | terbaru | Merangkai video demo | `pip install opencv-python` |
| ffmpeg | 6 ke atas | Merangkai dan memeriksa video | `ffmpeg -version` |
| scrcpy | 5 ke atas | Merekam layar untuk video demo | `scrcpy --version` |

Kalau Chromium bawaan playwright belum terpasang, pakai Chrome yang ada: `launch(channel="chrome")`.

## Tanpa memasang apa pun

Tiga proses di tab Actions menggantikan alat berat di laptop:

| Proses | Hasil |
|---|---|
| `Potret layar` | Gambar semua layar, terang dan gelap |
| `Film promo` | Film tegak, lebar, dan poster bergerak |
| `Uji APK` | Alur lengkap di emulator Android 11 dan 14 |

Jalankan dengan `gh workflow run <berkas>.yml --ref <cabang>`, lalu ambil hasilnya dengan `gh run download <id>`.

## Memeriksa gambar dan video

AI bisa melihat gambar, jadi lihat hasilnya, jangan menebak dari kode. Untuk video, susun bingkainya menjadi lembar periksa:

```bash
python agents/tools/lembar.py video.mp4 --tiap 1
```
