# Pilihan teknologi

Usulan 24 Desember 2026, menunggu pengesahan Adam. Kolom status membedakan yang sudah ada di repo dan yang baru rencana.

| Bagian | Pilihan | Alasan | Status |
|---|---|---|---|
| Aplikasi | Flutter, Material 3, go_router, http | Tiga anggota memakai Dart | Terpasang |
| State aplikasi | `setState` dan `FutureBuilder` lewat `AsyncView` | Cukup untuk delapan layar, tanpa pustaka tambahan | Terpasang |
| Server | Node.js 22, Express 5, TypeScript, Zod | Pola yang sudah Adam pakai | Terpasang |
| Kontrak | Skema Zod, OpenAPI dibuat otomatis | Server, tes, dan dokumen memakai satu sumber | Terpasang |
| Model AI | Gemini lewat `@google/genai`, di balik satu adaptor | Mendukung pemanggilan tool dan punya kuota gratis | Rencana |
| MCP | `@modelcontextprotocol/sdk` | Pustaka resmi, lisensi MIT | Rencana |
| Database | PostgreSQL di Neon, diakses dengan `pg` | Bangun sendiri saat dipanggil, aman untuk masa penjurian | Rencana |
| Login | Akun demo, token acak yang disimpan dalam bentuk hash | Pendaftaran pengguna tidak dibutuhkan di demo | Rencana |
| Email | Gmail API dengan izin `gmail.send`, ditambah mode demo | Juri bisa mencoba tanpa akun Google | Rencana |
| Deploy server | VPS Adam dengan HTTPS dan pm2 | Tidak tertidur saat dibuka juri | Rencana |
| Rilis aplikasi | APK di GitHub Releases | Diminta guidebook | Rencana |

## Yang perlu diperhatikan

- **Kuota gratis Gemini memakai data untuk pengembangan produk Google.** Isinya juga bisa dibaca peninjau manusia, dan Google meminta data pribadi tidak dikirim ke layanan tak berbayar ([ketentuan](https://ai.google.dev/gemini-api/terms)). Pakai data sintetis saja, atau aktifkan akun berbayar.
- **Kuota berbeda tiap model dan bisa berubah.** Cek di [halaman batas](https://ai.google.dev/gemini-api/docs/rate-limits) sebelum memilih model. Siapkan model cadangan di adaptor yang sama supaya demo tidak berhenti saat kuota habis.
- **Kunci API lama jangan dipakai ulang.** Buat kunci baru khusus Gandengin dan simpan hanya di `.env` server.
- **Neon gratis menidurkan database setelah 5 menit tanpa pemakaian** ([paket](https://neon.com/docs/introduction/plans)). Panggilan pertama sesudahnya lebih lambat, jadi buka aplikasi sebentar sebelum demo.
- **Kenapa bukan Supabase gratis:** proyeknya dijeda setelah sekitar satu minggu tanpa aktivitas ([harga](https://supabase.com/pricing)). Karya harus tetap bisa dibuka sampai 19 Januari.

## Variabel server yang akan ditambah

Tambahkan ke `backend/.env.example` dan `backend/src/config/env.ts` saat fiturnya dibuat, bukan sebelumnya.

| Nama | Untuk |
|---|---|
| `DATABASE_URL` | Sambungan PostgreSQL |
| `GEMINI_API_KEY`, `AI_MODEL` | Model AI |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET`, `GOOGLE_REDIRECT_URL` | Izin Gmail |
| `TOKEN_ENCRYPTION_KEY` | Mengenkripsi token Gmail di database |
| `EMAIL_MODE` | `demo` atau `live` |
