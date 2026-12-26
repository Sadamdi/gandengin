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
| panggung | #DDEFE4 | #2A5846 | Alas di belakang gambar produk |

Teks di atas jingga selalu tinta gelap, bukan putih, supaya kontrasnya lolos 4,5:1. Status selalu punya teks atau ikon, tidak hanya warna.

## Ilustrasi

Satu kios, satu dunia. Ke-18 gambar adalah barang yang ada di sekitar afiliator: kios dagangan, lampu cincin, kotak surat, kaleng kerupuk berisi uang, dan produk per kategori. Bentuknya dibuat di Blender lewat `design/ilustrasi`, dengan arsiran dua nada seperti cetak sablon dan cahaya dari kiri atas.

- Bentuk cincin dari logo berulang di lampu, jendela kaleng, dan kaca pembesar.
- Tidak ada jingga di ilustrasi. Kuning kunyit, merah bata, dan biru kaleng boleh, supaya jingga tetap berarti "menunggu keputusanmu".
- Gambar produk selalu berdiri di atas warna panggung, supaya terbaca di tema terang dan gelap.
- Langit di Beranda mengikuti jam di HP: matahari di siang hari, bulan di malam hari.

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
| Gambar produk berpindah dari kartu ke halamannya | Menunjukkan barang yang sama | Mengikuti perpindahan halaman |
| Kartu mengecil saat ditekan | Sentuhan terasa sebelum halaman terbuka | 140 ms |
| Kerangka isi saat memuat | Bentuk layar sudah benar sebelum datanya datang | Selama memuat |
| Isi daftar masuk berurutan | Mengarahkan mata dari atas ke bawah | 260 ms, jeda 40 ms, paling banyak enam |

Yang bergerak terus hanya yang menandai pekerjaan sedang berjalan. Semua gerak dimatikan kalau pengaturan "hapus animasi" di HP aktif, kecuali hitung mundur karena itu fungsi.

Untuk memeriksa gerak tanpa HP, jalankan `flutter test tool/rekam` di `frontend`. Setiap bingkai tersimpan di `build/rekam`. Untuk melihat semua layar terang dan gelap, jalankan `flutter test tool/layar` atau unduh hasil proses `Potret layar` di GitHub.

## Layar

| Layar | Keputusan pengguna di sini |
|---|---|
| Perkenalan | Coba geser kaitnya, atau lewati |
| Pembuka, Masuk, Daftar | Masuk, daftar, atau coba dulu |
| Beranda | Ada yang harus kuputuskan? Kalau tidak, mau promosi apa hari ini? |
| Cari | Beri tugas ke agent, telusuri sendiri, atau tambah produk sendiri |
| Tugas agent | Lihat langkahnya, lalu pilih hasilnya |
| Detail program | Cocok atau tidak: komisi, kira-kira dapat berapa, larangan |
| Proposal | Isi penerima dan rapikan kalimat |
| Izin | Geser untuk mengirim, ubah, atau tolak |
| Studio dan naskah | Perbaiki kalimat berisiko |
| Cek caption | Kalimat mana yang harus diubah |
| Rekam | Baca naskah di atas gambar kamera, lalu simpan ke galeri |
| Komisi | Mana yang belum cair, dan apa yang harus ditagih |
| Riwayat | Apa saja yang sudah dikerjakan agent |
| Akun | Tema, email terhubung, keluar, hapus akun |

Setiap layar yang memuat data punya keadaan memuat, kosong, gagal, dan tanpa internet, masing-masing dengan satu langkah berikutnya.
