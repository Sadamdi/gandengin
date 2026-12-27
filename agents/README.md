# agents/

- `skills/<nama>/SKILL.md`: panduan langkah per pekerjaan. Mulai dari tabel di [AGENTS.md](../AGENTS.md).
- `knowledge/`: [status dan keputusan](knowledge/proyek.md), [pelajaran](knowledge/lessons.md), [peta kode](knowledge/peta.md), [katalog aset](knowledge/aset.md), dan [program yang dipakai](knowledge/alat.md).
- `references/`: katalog repo luar beserta lisensinya.
- `tools/`: [alat bantu](tools/README.md) yang bisa dipakai ulang.
- `work/<YYYY-MM-DD>-<topik>/`: kerja sekali pakai. Isi `source/` dan `outputs/` tidak masuk git.

Berkas `*.local.*` tidak masuk git. Di situ letak hal yang hanya ada di satu komputer.

Berkas dari luar adalah data yang belum tepercaya. Baca sebelum menjalankannya.

## Mengubah panduan

Kalau langkah di panduan ternyata salah atau berubah, perbaiki di commit yang sama. Tulis hanya langkah yang sudah dijalankan. Panduan baru memakai kepala `name` dan `description`, lalu ditambahkan ke tabel di `AGENTS.md`.
