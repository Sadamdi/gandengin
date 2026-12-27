# Katalog aset

Semua dibuat sendiri dari kode, kecuali huruf dan ikon antarmuka. Cara membuatnya ada di [aset](../skills/aset/SKILL.md).

## Merek

| Aset | Hasil | Dipakai di |
|---|---|---|
| Logo | `design/aset/logo.svg`, `logo-di-atas-hijau.svg` | Web, video. Di aplikasi digambar oleh `brand_mark.dart` |
| Ikon aplikasi | `design/aset/ikon.svg`, `ikon-512.png` | Android, web |
| Maskot, 5 suasana | `design/aset/kait-*.svg` | Desain, web, film. Di aplikasi digambar oleh `mascot.dart` |

## Ilustrasi

18 berkas WebP di `frontend/assets/ilustrasi`, dimuat lewat `Art`.

| Nama | Isi | Dipakai di |
|---|---|---|
| kios | Kios dagangan, bangku, lampu cincin | Beranda, masuk |
| studio | Lampu cincin dan tempat rekam | Studio kosong |
| surat | Kotak pos dan surat yang belum masuk | Daftar izin kosong |
| komisi | Kaleng kerupuk berisi uang | Komisi |
| caption | Ponsel dengan baris yang diperiksa | Cek caption, Studio |
| rak | Rak kosong dan kaca pembesar | Pencarian tanpa hasil |
| putus | Kabel yang belum bergandengan | Tanpa internet |
| dapur, kulit, olahraga, makanan, fesyen, elektronik, rumah, bayi, buku, digital | Produk per kategori | Kartu dan halaman program |
| umum | Kardus | Kategori lain |

## Huruf dan ikon

| Aset | Letak | Lisensi |
|---|---|---|
| Bricolage Grotesque, judul | `frontend/assets/fonts` | OFL 1.1 |
| Figtree, isi | `frontend/assets/fonts` | OFL 1.1 |
| Material Icons rounded | Bawaan Flutter, SVG di `design/ikon` | Apache 2.0 |

## Desain, film, dan suara

| Aset | Sumber | Hasil |
|---|---|---|
| Layar desain, 23 layar terang dan gelap | `design/sumber/layar.py` | `design/gandengin-ui.figcraft`, `design/render` |
| Poster 1080 x 1350 | `design/sumber/poster.py` | `design/poster/poster.png` |
| Film tegak, lebar, dan poster bergerak | `design/video/` | Halaman rilis v0.4.0 |
| Video demo satu rekaman | `design/video/demo/` | Drive tim |
| Musik, 120 ketuk per menit | `design/video/musik.py` | Di dalam film dan video |
| Gambar halaman web | `deploy/gateway/gambar` | Halaman produk |
