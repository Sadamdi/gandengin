# Pelajaran

Tambah dengan `python agents/tools/record_lesson.py "isi pelajaran" --tag flutter`.

## [flutter] Izin internet harus ada di manifest utama
Proyek Flutter baru hanya memberi izin INTERNET pada build debug dan profile. Tanpa izin di `android/app/src/main/AndroidManifest.xml`, APK rilis tidak bisa menghubungi server.
(dicatat 2026-12-24)

## [flutter] Swap butuh key berbeda untuk isi yang berbeda
Swap butuh key berbeda untuk isi yang berbeda. AnimatedSwitcher menganggap dua anak tanpa key sebagai isi yang sama dan langsung membuang yang lama, jadi layar sempat hitam. Harness tes mematikan animasi, jadi nyalakan animasinya di tes untuk menangkap bug seperti ini.
(dicatat 2026-12-27)

## [emulator] Jangan pakai am start -W setelah pm clear
Jangan pakai am start -W setelah pm clear. Di Android 14 perintahnya bisa menunggu selamanya. Buka tanpa -W, lalu pastikan isi layarnya muncul.
(dicatat 2026-12-27)

## [flutter] Keyboard harus ditutup sendiri setelah mengirim formulir
Keyboard harus ditutup sendiri setelah mengirim formulir. Pakai FocusScope.of(context).unfocus(), karena keyboard yang tertinggal menutupi hasil di layar kecil.
(dicatat 2026-12-27)

## [emulator] Emulator bawaan terlalu kecil untuk merekam layar
Emulator bawaan terlalu kecil untuk merekam layar. Nyalakan dengan 8 inti dan 6 GB, dan batasi rekaman ke 30 bingkai per detik.
(dicatat 2026-12-27)

## [uji] Warna mirip bisa menipu penunggu layar
Warna mirip bisa menipu penunggu layar. Hijau muda dan merah muda di aplikasi hanya terpaut sedikit di penjumlahan RGB, jadi cek tepat pada warnanya dan lebih dari satu titik.
(dicatat 2026-12-27)

## [server] Batas laju masuk mengunci satu jaringan 15 menit
Batas laju masuk mengunci satu jaringan 15 menit. Jalankan uji serangan paling akhir, setelah uji fungsi.
(dicatat 2026-12-27)

## [flutter] SnackBar tidak terlihat dari dalam lembar bawah
SnackBar tidak terlihat dari dalam lembar bawah. Pesannya muncul di halaman yang tertutup lembar, jadi galat harus ditampilkan di dalam lembarnya.
(dicatat 2026-12-27)

## [flutter] Jawaban server bisa hilang padahal datanya sudah tersimpan
Jawaban server bisa hilang padahal datanya sudah tersimpan. Setelah itu versi di HP basi dan setiap percobaan ulang dijawab 409, jadi bandingkan isinya sebelum menyebutnya bentrok.
(dicatat 2026-12-27)

## [uji] Latihan alur penuh di emulator menemukan yang tidak tertangkap tes
Latihan alur penuh di emulator menemukan yang tidak tertangkap tes. Kalau skrip berhenti, lihat gambar layarnya dan log server sebelum menyalahkan skripnya.
(dicatat 2026-12-27)
