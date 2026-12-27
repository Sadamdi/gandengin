---
name: animasi
description: Menambah atau memperbaiki gerak di aplikasi, dari memilih gerak yang tepat sampai memeriksanya per bingkai.
---

# Animasi di aplikasi

## Perlu bergerak atau tidak

Gerak harus menjawab satu pertanyaan pengguna: dari mana ini datang, sedang apa, atau sudah berhasil belum. Kalau tidak menjawab apa pun, jangan ditambahkan.

- Yang bergerak terus hanya yang menandai pekerjaan sedang berjalan.
- Perayaan (`Burst`) hanya untuk izin yang tercatat dan di perkenalan.
- Jingga yang bergerak berarti ada keputusan yang ditunggu.

## Bahan yang sudah ada

Cari di sini sebelum membuat yang baru. Semuanya di `frontend/lib/core/widgets/`.

| Kebutuhan | Pakai | Berkas |
|---|---|---|
| Isi daftar masuk berurutan | `Appear(index: i)` | `appear.dart` |
| Berganti isi di tempat yang sama | `Swap` | `motion.dart` |
| Kartu keputusan yang menarik mata | `Hang` | `motion.dart` |
| Benda kecil yang baru muncul | `Pop` | `motion.dart` |
| Berpindah tab | `TabPanes` | `motion.dart` |
| Server sedang memeriksa teks | `ScanSweep(active: ...)` | `motion.dart` |
| Langkah agent | `StepChain` | `step_chain.dart` |
| Memberi izin | `HookSlider` | `hook_slider.dart` |
| Merayakan izin | `Burst` | `burst.dart` |
| Kartu yang bisa ditekan | `Pressable` | `pressable.dart` |
| Memuat | `Skeleton`, `Bone` | `skeleton.dart` |
| Tombol yang menunggu server | `BusyButton` | `busy_button.dart` |
| Gambar produk ke halamannya | `Hero` | `program_card.dart` |
| Keadaan agent | `Mascot` | Lihat [maskot](../maskot/SKILL.md) |

## Angka

Satu kurva `Motion.curve` dan tiga durasi: `quick` 140, `standard` 260, `slow` 480 ms. Ini berlaku untuk hampir semuanya. Durasi khusus hanya untuk gerak bermakna yang tercatat di tabel Gerak pada `docs/design/ARAH_DESAIN.md`; tambahkan barisnya kalau membuat yang baru.

- Yang masuk melambat di akhir. Yang pergi lebih cepat daripada yang datang.
- Jeda antar isi 40 ms, paling banyak enam isi. Isi ketujuh langsung tampil.
- Gerakkan posisi, skala, putaran, dan kepekatan. Hindari mengubah ukuran tata letak tiap bingkai.

## Menulisnya

1. Untuk gerak sekali jalan yang sederhana pakai `TweenAnimationBuilder`. Untuk yang diulang, dibalik, atau mengikuti jari pakai `AnimationController`, dan buang di `dispose`.
2. Setiap gerak memeriksa `context.stillMotion`. Hasil akhirnya tetap harus tampil tanpa animasi.
3. Mulai animasi di `didChangeDependencies`, bukan `initState`, karena pengaturan gerak dibaca dari `context`.
4. Untuk gambar bergerak pakai `CustomPainter(repaint: animasi)`, supaya hanya lukisannya yang diulang.
5. Nilai acak memakai benih tetap, supaya hasilnya sama dengan yang sudah diperiksa.
6. Setelah `await`, periksa `mounted` sebelum menyentuh layar.
7. Getaran (`HapticFeedback`) hanya untuk sentuhan yang mengubah sesuatu.

## Jebakan

- `Swap` butuh `key` berbeda untuk isi yang berbeda. Tanpa key, isi lama langsung hilang dan layar sempat hitam. Pakai `covers: true` kalau isi barunya punya latar penuh.
- Tes biasa mematikan animasi, jadi bug gerak tidak terlihat di sana. Nyalakan animasinya di tes itu, atau rekam bingkainya.
- `AnimatedSwitcher` mengunci durasi saat isinya dibuat. Mengubah pengaturan sesudahnya tidak berpengaruh.

## Memeriksa per bingkai

Gerak dinilai dari gambarnya, bukan dari kodenya.

```bash
cd frontend && flutter test tool/rekam/setuju_test.dart && cd ..
python agents/tools/lembar.py frontend/build/rekam/setuju --tiap 0.1 --ke frontend/build
```

Lihat lembarnya: ada bingkai kosong, benda melompat, teks menumpuk, atau warna pucat di tengah pergantian? Untuk layar yang belum punya perekam, salin salah satu tes di `frontend/tool/rekam` dan ganti alurnya.

Terakhir, coba dengan "hapus animasi" menyala: `adb shell settings put global transition_animation_scale 0`. Kembalikan ke 1 sesudahnya.
