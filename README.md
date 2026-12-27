# Gandengin

Asisten agen AI untuk afiliator yang bekerja dari HP: mencari produk, menulis naskah dan proposal, memeriksa kalimat berisiko, dan mencatat komisi.

Karya tim `pecut-eyay` untuk Tech League GDGoC IPB 2026/27, cabang Software Development.

> **Versi 0.5.2, 27 Desember 2026.** Alur dari mencari produk sampai merekam video dan mencatat komisi sudah berjalan di aplikasi. Pengiriman email dari server masih simulasi.

![Beranda, hasil pencarian, halaman program, studio, dan komisi](design/render/Aplikasi.png)

## Fitur utama

1. **Cari produk.** Agent mencari program afiliasi, menampilkan langkah dan alat yang dipakai, lalu menjelaskan alasannya. Produk dari etalase sendiri juga bisa dimasukkan.
2. **Proposal dan izin.** Agent menulis draf dari data program. Email tidak keluar sebelum pengguna menggeser kait. Kalau isinya berubah, izinnya batal.
3. **Naskah dan cek klaim.** Naskah video per adegan, dengan tanda pada kalimat yang berisiko melanggar aturan. Agent juga menulis caption dan tagarnya. Caption dari aplikasi lain bisa diperiksa juga.
4. **Rekam.** Naskah bergulir di atas gambar kamera sesuai lama videonya. Hasilnya masuk ke galeri HP. Jadwalkan tayangnya, nanti HP mengingatkan.
5. **Komisi.** Catatan yang cair, menunggu, ditahan, dan terpotong, dengan grafik per bulan. Untuk yang ditahan, agent menyusun surat banding dari alasan platform dan ceritamu.

Rinciannya ada di [ringkasan produk](docs/product/BRIEF.md).

## Memasang di HP

Lihat dulu di [halaman produk](https://gandengin.vercel.app), atau langsung:

1. Unduh APK terbaru dari [GitHub Releases](https://github.com/Sadamdi/gandengin/releases/latest). Pilih `arm64` untuk hampir semua HP, atau `arm32` untuk HP lama.
2. Buka berkasnya dan izinkan pemasangan dari peramban.
3. Tekan **Coba tanpa daftar**, atau buat akun.

Perlu Android 7 ke atas dan internet.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Aplikasi | Flutter 3.47.8, go_router 18, http 1, flutter_secure_storage 11 |
| Server | Node.js 22, TypeScript 6, Express 5, Zod 4 |
| Database | PostgreSQL, `pg` 8 |
| Berkas | Penyimpanan berprotokol S3 |
| Uji | flutter_test, Vitest 5, Supertest 7 |

Alasannya, termasuk model AI dan tempat deploy, ada di [pilihan teknologi](docs/TECH_STACK.md).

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
| `DATABASE_URL` | kosong | Alamat PostgreSQL. Kalau kosong, login memakai akun tiruan |
| `DEMO_EMAIL`, `DEMO_PASSWORD` | kosong | Akun yang dibuat `db:seed` |
| `AI_BASE_URL`, `AI_API_KEYS`, `AI_MODELS` | kosong | Layanan model AI. Kunci dan model boleh lebih dari satu, dipisah koma |
| `AI_PERSONA_FILE` | kosong | Berkas instruksi agent di luar repo, bentuknya di `backend/persona.example.md` |
| `PROGRAM_MCP_URL` | kosong | Registri program lewat MCP. Kalau kosong, hanya data contoh |
| `RUNS_PER_DAY` | `100` | Batas tugas agent per pengguna per hari |
| `GUEST_RUNS_PER_DAY` | `20` | Batas yang sama untuk akun coba |
| `TOTAL_RUNS_PER_DAY` | `800` | Batas tugas semua pengguna per hari |
| `STORAGE_*` | kosong | Penyimpanan berkas |

Variabel khusus server produksi dijelaskan di `backend/.env.example`.

Aplikasi menerima `API_BASE_URL` lewat `--dart-define`. Nilai bawaannya untuk emulator Android: `http://10.0.2.2:4000/api/v1`.

## Menjalankan

Server:

```bash
pnpm install
cp backend/.env.example backend/.env
pnpm dev:backend
```

Kalau memakai database sendiri, isi `DATABASE_URL` dan akun demo, lalu jalankan sekali:

```bash
pnpm --filter @gandengin/backend db:migrate
pnpm --filter @gandengin/backend db:seed
pnpm --filter @gandengin/backend services:check
```

Perintah terakhir memeriksa database, penyimpanan berkas, dan model AI.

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

Cara menerbitkan APK ada di [panduan rilis](docs/RELEASE.md).

## Contoh pemakaian

Cari program dari data contoh:

```bash
curl "http://localhost:4000/api/v1/programs?q=dapur"
```

Beri tugas ke agent. Contoh ini memakai token server tiruan:

```bash
curl -X POST http://localhost:4000/api/v1/runs \
  -H "Authorization: Bearer token-tiruan" \
  -H "Content-Type: application/json" \
  -d '{"kind":"find_programs","niche":"peralatan dapur"}'
```

Alur lengkapnya ada di [kontrak API](docs/API_CONTRACT.md).

## Akun demo

Tanpa `DATABASE_URL`, server menerima `demo@example.com` dengan kata sandi `demo`. Dengan database, akunnya mengikuti `DEMO_EMAIL` dan `DEMO_PASSWORD`, atau pakai tombol **Coba tanpa daftar** di aplikasi. Data program berlabel "Contoh" fiktif.

## Lisensi dan ucapan terima kasih

Kode berlisensi [MIT](LICENSE). Sumber pihak ketiga dicatat di [ATTRIBUTIONS](docs/ATTRIBUTIONS.md), dan pemakaian AI di [AI_DISCLOSURE](docs/AI_DISCLOSURE.md).

## Dokumen

- [Brainstorming](docs/product/BRAINSTORMING.md) dan [ringkasan produk](docs/product/BRIEF.md)
- [Arsitektur](docs/ARCHITECTURE.md), [rancangan agent](docs/AGENT.md), [pilihan teknologi](docs/TECH_STACK.md), [database](docs/DATABASE.md), [sambungan MCP](docs/MCP_CONNECTORS.md), [AI lokal](docs/AI_LOKAL.md), [uji keamanan](docs/KEAMANAN.md)
- [Pasang di server](docs/DEPLOY.md) dan [rilis APK](docs/RELEASE.md)
- [Kontrak API](docs/API_CONTRACT.md) dan [template fitur](docs/TEMPLATE_FITUR.md)
- [Arah desain](docs/design/ARAH_DESAIN.md), [berkas desain](design/README.md), [brief](docs/design/DESIGN_BRIEF.md), dan [referensi UI/UX](docs/design/UI_UX_REFERENCES.md)
- [Rencana versi 0.2](docs/product/RENCANA_APLIKASI.md)
- [Berkas lomba](docs/lomba/README.md): proposal, hasil uji, poster, dan video demo
- [Pembagian tugas](docs/lomba/PEMBAGIAN_TUGAS.md) dan [jadwal serta syarat lomba](docs/lomba/CHECKLIST.md)
- [Aturan kerja](AGENTS.md) dan [repo referensi](agents/references/REPOS.md)
