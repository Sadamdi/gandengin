---
name: maskot
description: Mengubah logo atau maskot Kait, menambah suasana hati, dan menggerakkannya di aplikasi, web, dan film.
---

# Maskot Kait dan logo

Kait adalah logo yang diberi wajah: cincin menjadi badan (agent), kait jingga menjadi tangan kanan (kamu). Wajahnya selalu menunjukkan keadaan agent. Kalau tidak ada keadaan yang ditunjukkan, jangan memasang maskot.

| Suasana | Di Flutter | Dipakai saat | Ciri |
|---|---|---|---|
| siap | `Mood.ready` | Belum ada tugas, layar kosong | Tangan turun, senyum kecil |
| kerja | `Mood.working` | Tugas agent berjalan | Tangan di depan, mata melirik |
| tunggu | `Mood.waiting` | Ada izin yang menunggu | Tangan kanan terangkat, mulut bulat |
| selesai | `Mood.done` | Tugas atau izin berhasil | Dua tangan terangkat, mata tertutup |
| bingung | `Mood.confused` | Gagal, atau ada temuan | Satu mata kecil, alis miring |

## Digambar di dua tempat

| Tempat | Berkas | Dipakai oleh |
|---|---|---|
| SVG | `design/sumber/gambar.py` | Desain, web, poster, film, ikon aplikasi |
| Flutter | `frontend/lib/core/widgets/mascot.dart` | Aplikasi, supaya bisa bergerak halus antar pose |

Keduanya memakai kotak 200 x 200 dan angka yang sama. **Ubah dua-duanya dalam satu commit.** Tangan di SVG boleh memakai busur, tetapi di Flutter harus dua kurva bezier bersambung (tujuh titik, 14 angka), supaya setiap pose bisa dicampur dengan pose lain.

Bagian tetap: badan lingkaran di (97, 104) jari-jari 50 tebal 18, kaki di x 80 dan 114, tangan kiri tebal 15, tangan kanan tebal 16. Muka krem `#FFF6E9`, tinta `#10241C`.

## Mengubah wajah atau pose

1. Ubah `MATA`, `MULUT`, atau `TANGAN` di `gambar.py`.
2. Lihat hasilnya di tiga latar dan tiga ukuran:

   ```bash
   python agents/tools/maskot.py maskot.png
   ```

   Wajah harus tetap terbaca di 40 titik. Kalau tidak, kurangi garisnya, jangan menambah.
3. Bangun ulang berkas SVG dan ikon: `python design/sumber/aset.py`.
4. Samakan `_Pose.of` dan `_paintMouth` di `mascot.dart`.
5. Potret layarnya dengan `flutter test tool/layar`, lalu lihat gambarnya.
6. Salinan untuk web ada di `deploy/gateway/gambar/kait.svg` dan `logo-di-atas-hijau.svg`. Perbarui kalau ikut berubah.

## Menambah suasana

Tambahkan hanya kalau agent punya keadaan baru yang belum terwakili. Isi satu kunci baru di `MATA`, `MULUT`, dan `TANGAN`, satu nilai di `enum Mood` beserta labelnya untuk pembaca layar, satu pose, dan satu cabang di `_paintMouth`. Dart menolak dibangun kalau ada `switch` yang terlewat.

## Gerak yang sudah ada

| Gerak | Kapan | Caranya |
|---|---|---|
| Berpindah pose | Suasana berganti | `_PoseTween`, 480 ms |
| Naik turun dan melirik | Hanya saat `working` | `_life` berulang 3 detik |
| Berkedip | Sekali tiap putaran | Tinggi mata mengecil di tengah putaran |
| Melambai | `waiting` dan `done` | Tangan berayun lalu mengecil sampai diam |
| Melompat | `done`, atau diketuk kalau `playful` | `_hop` 760 ms: menekuk, melayang, mendarat gepeng, tegak |

Yang bergerak terus hanya `working`. Suasana lain bergerak sekali lalu diam. Semua mati kalau pengguna menghapus animasi di HP.

## Pemakaian di Flutter

```dart
Mascot(mood: Mood.waiting, size: 96, onBoard: true)
```

- `onBoard: true` di atas papan hijau tua, supaya badannya hijau muda.
- `playful: true` hanya kalau maskotnya tidak berada di dalam kartu yang bisa ditekan.
- Satu maskot per layar.

## Logo

Kait lewat di depan cincin di atas, lalu di belakang cincin di bawah. Celah di persilangan diisi warna latar, jadi `logo(latar=...)` harus sama dengan warna di belakangnya. Di Flutter gambarnya ada di `brand_mark.dart`. Ikon satu warna untuk Android 13 dibuat tanpa celah oleh `aset.py`.

Jangan memutar, memberi gradasi, atau mengganti warna logo.
