# Rencana sambungan MCP

Belum ada sambungan yang dibuat. MCP (Model Context Protocol) adalah cara baku agar agent bisa memakai alat dari layanan lain.

| Layanan | Untuk | Akses | Catatan |
|---|---|---|---|
| [OpenAffiliate](https://github.com/Affitor/open-affiliate) | Cari program | Publik tanpa kunci: `https://openaffiliate.dev/mcp` | Dicoba 24 Desember 2026 dan menjawab. Tool yang relevan: `search_programs`, `get_program`, `list_categories` |
| Gmail | Kirim proposal | OAuth pengguna | Mulai dengan izin `gmail.send` saja |
| Kalender | Tenggat konten | OAuth pengguna | Setelah alur utama selesai |
| [Kinocut](https://github.com/KyaniteLabs/kinocut) | Edit video | Lokal di server, memakai FFmpeg | Lisensi Apache-2.0, belum dicoba |

## Program Indonesia

Registri OpenAffiliate berisi program global. Untuk contoh Indonesia, siapkan data sintetis yang diberi label. Jangan mengambil data Shopee atau TikTok dengan scraping. Akses API afiliasi resmi keduanya untuk Indonesia belum dipastikan.

## Gmail

- Aplikasi Google yang masih mode uji dibatasi 100 pengguna uji, dan izinnya berakhir setelah 7 hari ([Google](https://support.google.com/cloud/answer/15549945)).
- Izin membaca kotak masuk membawa kewajiban verifikasi yang lebih berat. Karena itu versi lomba cukup mengirim.
- Karya harus bisa diuji juri sampai 19 Januari 2027. Sediakan mode demo dengan kotak masuk simulasi yang diberi label jelas, lalu tunjukkan email sungguhan di video memakai akun uji tim.

## Syarat sebelum sambungan dipakai

- [ ] Pengguna melihat izin yang diminta dan bisa memutusnya kapan saja
- [ ] Token terenkripsi di server dan tidak pernah dikirim ke model
- [ ] Hanya tool yang terdaftar yang bisa dipanggil, dengan batas waktu
- [ ] Jalur gagal diuji: izin ditolak, token kedaluwarsa, layanan mati
- [ ] Aksi keluar melewati gerbang persetujuan
