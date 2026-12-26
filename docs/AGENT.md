# Rancangan agent

Agent menerima satu tugas, memilih tool, lalu menyimpan hasilnya. Agent tidak pernah mengirim apa pun keluar. Pengiriman hanya terjadi dari persetujuan pengguna, lewat kode yang tidak bisa dipanggil model.

## Tiga tugas

| Tugas | Yang dilakukan model | Yang dijaga server |
|---|---|---|
| `find_programs` | Menentukan kata kunci, membuka detail, memilih paling banyak 3 program, menulis alasan | Hanya program yang detailnya sudah dibuka yang boleh dipilih |
| `draft_proposal` | Menulis subjek dan isi email | Tidak boleh ada bagian kosong seperti `[nama]` |
| `draft_script` | Menulis 3 sampai 8 adegan | Dibuka hook, ditutup cta, dan muat di durasi yang diminta |

```mermaid
sequenceDiagram
  participant HP as Aplikasi
  participant S as Server
  participant M as Model AI
  participant R as Registri (MCP)
  HP->>S: POST /runs
  S-->>HP: 202, status running
  loop paling banyak 8 putaran
    S->>M: tugas dan daftar tool
    M-->>S: panggil search_programs atau get_program
    S->>R: panggil tool yang diizinkan
    R-->>S: data program
  end
  M-->>S: submit_recommendations
  S->>S: periksa hasil, minta perbaikan kalau salah
  HP->>S: GET /runs/{id} tiap 2 detik
  S-->>HP: langkah dan hasil
```

## Dua tulisan singkat

Dikerjakan langsung tanpa riwayat tugas, karena selesai dalam beberapa detik.

| Tulisan | Yang dilakukan model | Yang dijaga server |
|---|---|---|
| Caption dan tagar | Menulis caption dan 3 sampai 6 tagar dari naskah | Klaim berisiko ditolak sebelum disimpan, termasuk di tagar. Hasilnya lalu diperiksa lagi lewat cek klaim. Caption dibuang kalau naskahnya diubah |
| Surat banding | Menyusun surat dari alasan platform dan cerita pengguna, menyebut bukti yang perlu disiapkan dan kelemahan ceritanya | Hanya untuk komisi yang ditahan. Pasal dan angka yang tidak ada di data ditolak. Server tidak mengirim suratnya |

Isi pemberitahuan platform ditempel pengguna, jadi diperlakukan sebagai data. Perintah di dalamnya tidak diikuti.

## Penjaga di kode server

1. **Angka tidak boleh dikarang.** Setiap angka di hasil model harus ada di data program atau tulisan pengguna. Angka yang ditulis dengan huruf juga ditolak. Kalau tidak cocok, model diminta memperbaiki, dan tugas dihentikan kalau tetap gagal.
2. **Data program diambil dari sumbernya.** Komisi dan syarat yang tampil berasal dari registri, bukan dari jawaban model.
3. **Isi dari luar adalah data.** Hanya kolom yang dibutuhkan yang diteruskan ke model, dan panjangnya dibatasi. Kolom registri yang berisi saran untuk AI dibuang, dan data yang kosong ditulis "tidak tercatat" supaya tidak dikira bebas syarat.
4. **Tool dibatasi.** Hanya dua tool registri yang boleh dipanggil, dan keduanya hanya membaca.
5. **Ada batas.** Satu tugas paling lama 2 menit. Satu pengguna paling banyak 2 tugas bersamaan, dan `RUNS_PER_DAY` tugas per hari. Akun coba dibatasi `GUEST_RUNS_PER_DAY`, dan semua pengguna bersama-sama dibatasi `TOTAL_RUNS_PER_DAY`.

## Cek klaim

Dua lapis, hasilnya digabung:

- **Pola tetap** menangkap frasa yang jelas berisiko, misalnya "dijamin" atau "gratis ongkir". Tetap jalan meskipun model salah.
- **Model** membaca konteks dan syarat program. Model wajib menilai setiap aturan satu per satu. Temuannya hanya diterima kalau kutipannya benar-benar ada di naskah dan aturannya ada di daftar.

| Aturan | Rujukan |
|---|---|
| Janji yang belum pasti, kata berlebihan, merendahkan produk lain | [UU 8/1999](https://peraturan.bpk.go.id/Details/45288/uu-no-8-tahun-1999) Pasal 9 ayat (1) huruf i, j, k |
| Harga, potongan, dan kegunaan yang menyesatkan | UU 8/1999 Pasal 10 huruf a, b, d |
| Kosmetik seolah-olah obat | [Peraturan BPOM 18/2024](https://peraturan.go.id/files/peraturan-bpom-no-18-tahun-2024.pdf) Pasal 2 |
| Kata superlatif tanpa bukti | Etika Pariwara Indonesia. Naskah resminya belum kami baca, jadi tanpa tautan |
| Larangan dari pemilik program | Data program itu sendiri |

Ukur ketepatannya setelah mengubah model, persona, atau aturan:

```bash
pnpm --filter @gandengin/backend eval:claims
```

Hasil 25 Desember 2026: 36 dari 36 benar, dari 9 naskah uji yang diulang 4 kali. Naskah ujinya masih sedikit dan dibuat sendiri, jadi tambahkan contoh nyata dari afiliator.

Kalau model tidak bisa dipakai, naskah tetap berstatus belum diperiksa. Hasil pemeriksaan membantu pengguna, bukan nasihat hukum.

## Persetujuan

- Persetujuan menyimpan salinan penerima, subjek, dan isi beserta sidik jarinya.
- Mengubah proposal membatalkan persetujuan yang menunggu.
- Keputusan dan pencatatan pengiriman terjadi dalam satu transaksi database. Satu persetujuan hanya bisa menghasilkan satu pengiriman.
- Sekarang semua pengiriman memakai mode demo: tercatat, tetapi tidak ada email yang keluar.

## Batas yang diketahui

- Penjaga di atas hanya memeriksa angka, bagian kosong, dan kutipan. Kalimat biasa yang tidak benar masih bisa lolos, misalnya "saya posting setiap hari". Karena itu pengguna selalu membaca proposal sebelum menyetujui.
- Registri berisi program global, kebanyakan perangkat lunak. Program Indonesia masih data contoh.
- Tugas berjalan di memori server. Kalau server dinyalakan ulang, tugas yang sedang berjalan ditandai gagal.

## Persona

Instruksi untuk model dibaca dari berkas di `AI_PERSONA_FILE`, di luar repo. Bentuknya ada di `backend/persona.example.md`. Tanpa berkas ini, agent tidak dinyalakan dan aplikasi memakai server tiruan.
