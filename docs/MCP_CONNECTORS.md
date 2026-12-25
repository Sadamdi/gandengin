# Rencana sambungan MCP

Belum ada sambungan yang dibuat. MCP (Model Context Protocol) adalah cara baku agar agent bisa memakai alat dari layanan lain.

| Layanan | Untuk | Akses | Catatan |
|---|---|---|---|
| Registri program afiliasi | Cari program | Publik tanpa kunci, alamatnya di `PROGRAM_MCP_URL` | Dicoba 24 Desember 2026 dan menjawab. Tool yang relevan: `search_programs`, `get_program`, `list_categories` |
| Email | Kirim proposal | OAuth pengguna | Mulai dengan izin kirim saja, tanpa membaca kotak masuk |
| Kalender | Tenggat konten | OAuth pengguna | Setelah alur utama selesai |
| [Kinocut](https://github.com/KyaniteLabs/kinocut) | Edit video | Lokal di server, memakai FFmpeg | Lisensi Apache-2.0, belum dicoba |

## Program Indonesia

Registri itu berisi program global. Untuk contoh Indonesia, siapkan data sintetis yang diberi label. Jangan mengambil data lokapasar dengan scraping. Akses API afiliasi resminya untuk Indonesia belum dipastikan.

## Email

- Aplikasi yang masih mode uji biasanya dibatasi jumlah pengguna dan masa izinnya. Cek aturan penyedia sebelum memilih akun uji.
- Izin membaca kotak masuk membawa kewajiban verifikasi yang lebih berat. Karena itu versi lomba cukup mengirim.
- Karya harus bisa diuji juri sampai 19 Januari 2027. Sediakan mode demo dengan kotak masuk simulasi yang diberi label jelas, lalu tunjukkan email sungguhan di video memakai akun uji tim.

## Syarat sebelum sambungan dipakai

- [ ] Pengguna melihat izin yang diminta dan bisa memutusnya kapan saja
- [ ] Token terenkripsi di server dan tidak pernah dikirim ke model
- [ ] Hanya tool yang terdaftar yang bisa dipanggil, dengan batas waktu
- [ ] Jalur gagal diuji: izin ditolak, token kedaluwarsa, layanan mati
- [ ] Aksi keluar melewati gerbang persetujuan
