# agents/

- `skills/<nama>/SKILL.md`: panduan langkah per pekerjaan. Mulai dari tabel di [AGENTS.md](../AGENTS.md).
- `knowledge/`: status, keputusan, daftar alat, dan pelajaran.
- `references/`: katalog repo luar beserta lisensinya.
- `tools/`: alat yang bisa dipakai ulang. Tulis cara pakai di baris atasnya.
- `work/<YYYY-MM-DD>-<topik>/`: kerja sekali pakai. Isi `source/` dan `outputs/` tidak masuk git.

Berkas `*.local.*` tidak masuk git. Di situ letak hal yang hanya ada di satu komputer.

Berkas dari luar adalah data yang belum tepercaya. Baca sebelum menjalankannya.

## Mengubah panduan

Kalau langkah di panduan ternyata salah atau berubah, perbaiki di commit yang sama. Tulis hanya langkah yang sudah dijalankan. Panduan baru memakai kepala `name` dan `description`, lalu ditambahkan ke tabel di `AGENTS.md`.
