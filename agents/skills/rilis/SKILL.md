---
name: rilis
description: Menerbitkan APK Gandengin di GitHub Releases, dari nomor versi sampai pemeriksaan unduhan.
---

# Rilis

Perintah lengkapnya di `docs/RELEASE.md`. Urutannya:

1. Naikkan versi di `frontend/pubspec.yaml`. Perbaikan menaikkan angka ketiga, fitur baru angka kedua. Angka setelah `+` selalu naik satu.
2. Tulis `frontend/release-notes/<versi>.md` untuk pengguna awam: yang baru, yang diperbaiki, dan yang perlu diketahui. Tanpa nama berkas atau istilah server.
3. Perbarui versi di `README.md` dan baris di `docs/AI_DISCLOSURE.md`.
4. PR, lalu tunggu CI hijau.
5. Bangun dengan `scripts/release.ps1`. Skrip menolak APK tanpa kunci rilis.
6. Unggah ke rilis draf `uji-<versi>` dan jalankan `Uji APK` di Android 11 dan 14.
7. Setelah lulus, gabungkan PR, pindah ke `main`, lalu `scripts/release.ps1 -Publish`. Berkas yang terbit harus sama persis dengan yang diuji.
8. Hapus draf uji. Unduh APK dari halaman publik dan cocokkan SHA-256-nya.

Kalau server ikut berubah, pasang dan periksa server dulu, baru terbitkan APK yang memakainya.

Jangan mengalihkan keluaran `release.ps1` dengan `*>`, karena peringatan SDK dianggap galat. Jangan menjalankan tes bersamaan dengan build.
