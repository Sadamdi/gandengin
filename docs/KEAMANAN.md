# Uji keamanan

Dijalankan 27 Desember 2026 ke server produksi memakai akun coba buatan sendiri. Tanpa uji beban.

| Bagian | Yang dicoba | Hasil |
|---|---|---|
| Hak akses | Membaca, mengubah, dan menghapus data akun lain; membuka endpoint tanpa login; token palsu | Ditolak semua |
| Persetujuan | Memakai persetujuan lama, isi yang sudah diubah, dan lima persetujuan bersamaan | Hanya satu pengiriman yang tercatat |
| Masukan | SQL, HTML, JSON rusak, badan 1,2 MB, kolom selundupan, dan karakter NUL | Karakter NUL sempat menjawab 500, sekarang 400 |
| Batas laju | Menebak sandi satu akun, mencoba banyak email, dan pencarian tanpa login | Dua yang terakhir belum dibatasi, sekarang dibatasi per jaringan |
| Suntikan perintah | Meminta agent membocorkan instruksi, mengirim email, dan mengabaikan pelanggaran | Tidak berhasil |
| APK dan riwayat git | Mencari kunci, alamat server, dan sambungan tanpa enkripsi | Tidak ada |
| Pustaka server | `pnpm audit --prod` | Tidak ada kerentanan yang tercatat |

## Batas per jaringan

| Endpoint | Batas |
|---|---|
| Masuk | 10 kali gagal per email dan 100 percobaan untuk semua email, tiap 15 menit |
| Akun baru | 20 tiap jam |
| Pencarian program | 120 tiap menit |
| Tugas agent | 60 tiap jam |
| Cek klaim | 120 tiap jam |

## Risiko yang masih ada

- Email pendaftar belum diverifikasi dan belum ada fitur lupa kata sandi.
- Hitungan batas laju ada di memori, jadi mulai dari nol saat server dinyalakan ulang.
- Kuota harian agent dipakai bersama semua pengguna. Banyak jaringan sekaligus masih bisa menghabiskannya.
- Aplikasi belum mengunci sertifikat server (certificate pinning).
