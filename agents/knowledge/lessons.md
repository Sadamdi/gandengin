# Pelajaran

Tambah dengan `python agents/tools/record_lesson.py "isi pelajaran" --tag flutter`.

## [flutter] Izin internet harus ada di manifest utama
Proyek Flutter baru hanya memberi izin INTERNET pada build debug dan profile. Tanpa izin di `android/app/src/main/AndroidManifest.xml`, APK rilis tidak bisa menghubungi server.
(dicatat 2026-12-24)
