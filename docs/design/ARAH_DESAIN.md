# Arah desain Gandengin

Dibaca sebagai: aplikasi kerja harian untuk afiliator yang bekerja sendiri dari HP, gaya hangat dan tegas, dial ENERGY 2 / RHYTHM 2 / MOTION 2.

Berkas desain: [`design/gandengin-ui.figcraft`](../../design/gandengin-ui.figcraft). Cara membukanya ada di [`design/README.md`](../../design/README.md).

## Satu ide: gandengan

"Gandeng" berarti berpegangan. Cincin adalah agent, kait adalah kamu. Bentuk ini dipakai di empat tempat, dan selalu punya arti:

| Tempat | Arti |
|---|---|
| Logo | Huruf g dari cincin dan kait yang mengunci |
| Rantai langkah | Tiap langkah agent adalah mata rantai. Langkah selesai tersambung ke langkah berikutnya |
| Geser untuk mengirim | Kait ditarik ke cincin. Begitu mengunci, email dikirim |
| Maskot Kait | Wajahnya menunjukkan keadaan agent: siap, bekerja, menunggu, selesai, bingung |

## Warna

Hijau berarti pekerjaan agent. **Jingga hanya untuk hal yang menunggu keputusanmu.** Kalau layar tidak punya jingga, tidak ada yang perlu kamu putuskan.

| Token | Terang | Gelap | Dipakai untuk |
|---|---|---|---|
| latar | #F3F6F1 | #0D1512 | Dasar layar |
| permukaan | #FFFFFF | #16211C | Kartu, isian |
| tinta | #10241C | #EAF2EC | Teks utama |
| redup | #55675E | #9DB0A5 | Teks pendukung |
| garis | #D5DFD6 | #2C3B33 | Batas isian dan pemisah |
| utama | #0B6B4B | #5CC79A | Tombol biasa, tautan, langkah selesai |
| utamaLembut | #DDEFE4 | #173A2B | Latar pilihan aktif |
| aksi | #FF7A3D | #FF8E58 | Keputusan yang ditunggu |
| aksiLembut | #FFE7D9 | #3D2416 | Latar keputusan |
| bahaya | #B3261E | #FFB4AB | Gagal, risiko tinggi |
| papan | #0B4B36 | #103528 | Papan kepala Beranda dan Masuk |

Teks di atas jingga selalu tinta gelap, bukan putih, supaya kontrasnya lolos 4,5:1. Status selalu punya teks atau ikon, tidak hanya warna.

## Huruf

- **Bricolage Grotesque** untuk judul: bentuknya tidak rata seperti tulisan tangan di papan toko, cocok untuk orang yang berjualan.
- **Figtree** untuk isi: jelas di ukuran kecil dan angkanya mudah dibandingkan.

Ukuran: judul layar 28, judul kartu 20, isi 16, pendukung 14, keterangan 13.

## Ruang dan sudut

Jarak kelipatan 4. Tepi layar 20. Sudut: isian dan tombol 14, kartu 20, lembar bawah 28. Tidak ada tombol berbentuk kapsul. Bayangan hanya untuk lembar yang benar-benar melayang di atas layar.

## Gerak

Satu kurva: `cubic(0.2, 0, 0, 1)`. Tiga durasi: 140, 260, dan 480 ms.

| Gerak | Gunanya | Durasi |
|---|---|---|
| Kait mengunci cincin di layar pembuka | Memperkenalkan bentuk utama, sekali | 1,1 detik |
| Hijau mengalir turun di batang rantai | Menandai langkah agent selesai dan tersambung | 480 ms |
| Cincin membesar saat kait mendekat, lalu gelombang keluar | Menunjukkan batas menyetujui, lalu menegaskan keputusannya | Mengikuti jari, lalu 600 ms |
| Cincin dan kait kecil terlempar | Merayakan izin yang tercatat. Hanya di sini dan di perkenalan | 1,4 detik |
| Kartu jingga berayun dari tepi atasnya | Menarik mata ke keputusan yang ditunggu | 1,1 detik |
| Maskot berkedip dan melirik | Agent sedang bekerja atau menunggu | Selama keadaannya memang begitu |
| Maskot melompat | Tugas selesai, atau diketuk | 760 ms |
| Garis menyapu naskah | Server sedang memeriksa kalimatnya | Selama diperiksa |
| Hitung mundur di mode baca | Memberi waktu menatap kamera | 3 detik |
| Angka komisi terbang ke detail | Menunjukkan program mana yang dibuka | Mengikuti perpindahan halaman |
| Isi tab masuk dari arah tab yang dipilih | Menunjukkan letaknya | 260 ms |
| Kerangka isi saat memuat | Bentuk layar sudah benar sebelum datanya datang | Selama memuat |
| Isi daftar masuk berurutan | Mengarahkan mata dari atas ke bawah | 260 ms, jeda 40 ms, paling banyak enam |

Yang bergerak terus hanya yang menandai pekerjaan sedang berjalan. Semua gerak dimatikan kalau pengaturan "hapus animasi" di HP aktif, kecuali hitung mundur karena itu fungsi.

Untuk memeriksa gerak tanpa HP, jalankan `flutter test tool/rekam` di `frontend`. Setiap bingkai tersimpan di `build/rekam`.

## Layar

| Layar | Keputusan pengguna di sini |
|---|---|
| Perkenalan | Coba geser kaitnya, atau lewati |
| Pembuka, Masuk, Daftar | Masuk, daftar, atau coba dulu |
| Beranda | Ada yang harus kuputuskan? Kalau tidak, mau promosi apa hari ini? |
| Cari | Beri tugas ke agent, atau telusuri sendiri |
| Tugas agent | Lihat langkahnya, lalu pilih hasilnya |
| Detail program | Cocok atau tidak: komisi, masa cookie, larangan |
| Proposal | Isi penerima dan rapikan kalimat |
| Persetujuan | Geser untuk mengirim, ubah, atau tolak |
| Studio dan naskah | Perbaiki kalimat berisiko |
| Mode baca | Rekam sambil membaca |
| Riwayat | Apa saja yang sudah dikerjakan agent |
| Akun | Tema, email terhubung, keluar |

Setiap layar yang memuat data punya keadaan memuat, kosong, gagal, dan tanpa internet, masing-masing dengan satu langkah berikutnya.
