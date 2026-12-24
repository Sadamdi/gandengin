# Gandengin

Asisten agen AI untuk afiliator yang bekerja dari HP: mencari produk, merancang proposal, mengirim email setelah disetujui, dan menyiapkan konten.

Karya tim `pecut-eyay` untuk Tech League GDGoC IPB 2026/27, cabang Software Development.

> **Status 24 Desember 2026:** kerangka awal. Pencarian program sudah berjalan dengan data contoh. Agent, email, dan naskah masih dijawab server tiruan, dan tiga layar lain masih penanda.

## Fitur utama (rencana)

1. Cari dan bandingkan program afiliasi sesuai niche.
2. Rancang proposal kerja sama dari data program.
3. Kirim email lewat akun pengguna, hanya setelah disetujui.
4. Susun naskah dan tandai klaim yang berisiko melanggar aturan.
5. Rakit video sederhana, jika empat fitur pertama selesai.

Rinciannya ada di [ringkasan produk](docs/product/BRIEF.md).

## Teknologi

| Bagian | Teknologi |
|---|---|
| Aplikasi | Flutter 3.47.8, go_router 18, http 1 |
| Server | Node.js 22, TypeScript 6, Express 5, Zod 4 |
| Uji | flutter_test, Vitest 5, Supertest 7 |

Usulan model AI, database, dan tempat deploy ada di [pilihan teknologi](docs/TECH_STACK.md).

## Kebutuhan sistem

- Node.js 22 atau lebih baru
- pnpm 10.33
- Flutter 3.47.8
- JDK 17 dan Android SDK

## Variabel lingkungan

Salin `backend/.env.example` menjadi `backend/.env`.

| Nama | Bawaan | Fungsi |
|---|---|---|
| `NODE_ENV` | `development` | Mode server |
| `PORT` | `4000` | Port server |
| `CORS_ORIGINS` | `http://localhost:5173` | Asal web yang diizinkan, dipisah koma |
| `LOG_LEVEL` | `info` | Tingkat log |
| `MOCK_API` | `false` | Jawab endpoint yang belum dibuat dengan data tiruan. Berkas contoh mengisinya `true` |

Aplikasi menerima `API_BASE_URL` lewat `--dart-define`. Nilai bawaannya untuk emulator Android: `http://10.0.2.2:4000/api/v1`.

## Menjalankan

Server:

```bash
pnpm install
cp backend/.env.example backend/.env
pnpm dev:backend
```

Aplikasi, di terminal lain:

```bash
cd frontend
flutter pub get
flutter run
```

Untuk web, jalankan `flutter run -d chrome --web-port 5173 --dart-define=API_BASE_URL=http://localhost:4000/api/v1`.

Memeriksa semuanya:

```bash
pnpm check
cd frontend && flutter analyze && flutter test
```

APK belum dirilis. Cara pasangnya akan ditulis di sini setelah ada di GitHub Releases.

## Contoh pemakaian

Cari program dari data contoh:

```bash
curl "http://localhost:4000/api/v1/programs?q=dapur"
```

Beri tugas ke agent. Sekarang jawabannya masih tiruan:

```bash
curl -X POST http://localhost:4000/api/v1/runs \
  -H "Authorization: Bearer token-tiruan" \
  -H "Content-Type: application/json" \
  -d '{"kind":"find_programs","niche":"peralatan dapur"}'
```

Alur lengkapnya ada di [kontrak API](docs/API_CONTRACT.md).

## Akun demo

Login asli belum dibuat. Server tiruan menerima `demo@example.com` dengan kata sandi `demo`. Semua datanya sintetis.

## Lisensi dan ucapan terima kasih

Kode berlisensi [MIT](LICENSE). Sumber pihak ketiga dicatat di [ATTRIBUTIONS](docs/ATTRIBUTIONS.md), dan pemakaian AI di [AI_DISCLOSURE](docs/AI_DISCLOSURE.md).

## Dokumen

- [Brainstorming](docs/product/BRAINSTORMING.md) dan [ringkasan produk](docs/product/BRIEF.md)
- [Arsitektur](docs/ARCHITECTURE.md), [pilihan teknologi](docs/TECH_STACK.md), [database](docs/DATABASE.md), [sambungan MCP](docs/MCP_CONNECTORS.md)
- [Kontrak API](docs/API_CONTRACT.md) dan [template fitur](docs/TEMPLATE_FITUR.md)
- [Brief desain](docs/design/DESIGN_BRIEF.md) dan [referensi UI/UX](docs/design/UI_UX_REFERENCES.md)
- [Pembagian tugas](docs/lomba/PEMBAGIAN_TUGAS.md) dan [jadwal serta syarat lomba](docs/lomba/CHECKLIST.md)
- [Aturan kerja](AGENTS.md) dan [repo referensi](agents/references/REPOS.md)
