# Pilihan teknologi

Disahkan 25 Desember 2026. Nama penyedia, nama model, dan alamat layanan hanya ada di env.

| Bagian | Pilihan | Alasan | Status |
|---|---|---|---|
| Aplikasi | Flutter, Material 3, go_router, http | Tiga anggota memakai Dart | Terpasang |
| State aplikasi | `setState` dan `FutureBuilder` lewat `AsyncView` | Cukup untuk delapan layar, tanpa pustaka tambahan | Terpasang |
| Server | Node.js 22, Express 5, TypeScript, Zod | Sudah dikuasai pemegang backend | Terpasang |
| Kontrak | Skema Zod, OpenAPI dibuat otomatis | Server, tes, dan dokumen memakai satu sumber | Terpasang |
| Database | PostgreSQL terkelola, diakses dengan `pg` | Tidak membebani server yang kecil | Terpasang |
| Login | Token acak, disimpan dalam bentuk hash | Sesi bisa dicabut dan kebocoran database tidak membuka akun | Terpasang |
| Berkas | Penyimpanan berprotokol S3 | Video tidak memenuhi disk server | Terpasang, belum dipakai fitur |
| Model AI | Endpoint berformat chat completions, lewat `AiClient` | Penyedia bisa diganti lewat env | Terpasang |
| AI di HP | Model ringan yang diunduh pengguna | Merapikan teks tanpa internet | [Rencana](AI_LOKAL.md) |
| Agent | Ditulis sendiri di `modules/agent`, tanpa kerangka agent | Alurnya pendek dan penjaganya harus mudah dijelaskan | [Terpasang](AGENT.md) |
| MCP | `@modelcontextprotocol/sdk` | Pustaka resmi, lisensi MIT | Terpasang untuk registri program |
| Email | OAuth dengan izin kirim saja, ditambah mode demo | Juri bisa mencoba tanpa akun email | Mode demo terpasang |
| Deploy | Server sendiri lewat terowongan HTTPS, dengan gerbang beralamat tetap | Gratis dan tidak tertidur | [Terpasang](DEPLOY.md) |
| Rilis aplikasi | APK di GitHub Releases | Diminta guidebook | Rencana |

## Yang perlu diperhatikan

- **Pakai data sintetis untuk model AI.** Layanan tak berbayar bisa memakai isi permintaan untuk pengembangan produknya.
- **Kuota habis atau layanan sibuk.** `AiClient` mencoba kunci lain, lalu model berikutnya di `AI_MODELS`.
- **Database tidur saat lama tidak dipakai.** Panggilan pertama sesudahnya lebih lambat, jadi buka aplikasi sebentar sebelum demo.
- **Database lokal dan produksi terpisah.** Jangan memakai `DATABASE_URL` produksi di laptop.

## Persona AI

Persona dan instruksi utama agent tidak ditulis di kode. Berkasnya disimpan di luar repo dan letaknya diisi di `AI_PERSONA_FILE`. Bentuknya ada di `backend/persona.example.md`.
