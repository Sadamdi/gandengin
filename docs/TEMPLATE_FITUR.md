# Template fitur

Contoh yang sudah berjalan adalah pencarian program. Salin polanya, lalu ganti isinya.

## Fitur Flutter

Contoh: `frontend/lib/features/discover/`.

```text
features/<nama>/
├── data/<nama>.dart              model dan fromJson
├── data/<nama>_repository.dart   memanggil ApiClient
└── <nama>_page.dart              layar
```

1. Lihat bentuk datanya di `docs/openapi.json`, lalu buat model. Isi hanya kolom yang dipakai.
2. Buat repository. Layar tidak memanggil `ApiClient` langsung.
3. Buat layar dengan `AsyncView` supaya keadaan memuat, gagal, dan kosong seragam.
4. Ambil klien dengan `ApiScope.of(context)`. Tab baru didaftarkan di `core/router.dart`.
5. Ambil warna dan huruf dari `Theme.of(context)`, bukan ditulis langsung.
6. Buat tes dengan `test/fake_api.dart`. Uji tampilan berhasil, kosong, dan gagal. Contoh: `test/discover_page_test.dart`.

## Modul backend

Contoh: `backend/src/modules/programs/`.

```text
modules/<nama>/
├── <nama>.routes.ts       alamat
├── <nama>.controller.ts   baca permintaan, kirim jawaban
├── <nama>.service.ts      aturan bisnis
└── <nama>.repository.ts   database atau layanan luar
```

1. Ubah kontrak dulu jika perlu: `contract/schemas.ts`, `contract/endpoints.ts`, lalu `pnpm contract`.
2. Buat repository sebagai interface supaya sumber data bisa diganti di tes.
3. Service melempar `AppError`. Controller tidak menangkap galat sendiri.
4. Periksa isi permintaan dengan `parse(skema, nilai)` atau `validateBody(skema)`.
5. Pasang modul di `app.ts` sebelum server tiruan. Modul asli otomatis menggantikan tiruannya.
6. Buat tes seperti `tests/contract.test.ts`, lalu ubah status endpoint di `docs/API_CONTRACT.md` menjadi Asli.

Tool baru untuk agent harus punya tingkat risiko di kode server. Tool yang mengirim sesuatu keluar tidak boleh dijalankan sebelum ada persetujuan yang cocok.
