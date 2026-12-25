# Usulan arsitektur

Yang sudah berjalan: login, database, penyimpanan berkas, dan pencarian program dengan data contoh. Endpoint lain masih dijawab server tiruan. Bagian lain di dokumen ini adalah rencana untuk diputuskan dan dibangun tim.

```mermaid
flowchart LR
  HP["Aplikasi Flutter"] -->|HTTPS| API["Server Express"]
  API --> Agent["Agent: rencana dan pilih tool"]
  Agent --> Gerbang{"Perlu persetujuan?"}
  Gerbang -->|"tidak, hanya membaca"| MCP["Klien MCP"]
  Gerbang -->|ya| Antre["Antrean persetujuan"]
  Antre --> HP
  HP -->|"pengguna setuju"| MCP
  MCP --> Program["Registri program"]
  MCP --> Email["Layanan email"]
  API --> DB[("Database")]
  API --> Berkas[("Penyimpanan berkas")]
  HP -.->|"tanpa internet"| Lokal["Model ringan di HP"]
  API --> Render["Pekerja video"]
```

## Pilihan yang dibandingkan

| Pilihan | Kelebihan | Kekurangan |
|---|---|---|
| **A. Agent di server, HP sebagai pengendali (usulan)** | Kunci API tidak ada di APK, mudah dideploy dan dicatat | Butuh internet |
| B. Agent dan model di HP | Data tetap di HP | Berat, dan model kecil sering salah saat memilih tool |
| C. Agent mengendalikan aplikasi lain lewat layar | Demo menarik | Rapuh dan izinnya sangat luas |

Model ringan di HP tetap dipakai sebagai pelengkap, bukan pengganti agent. Lihat [AI lokal](AI_LOKAL.md).

## Alamat publik

```mermaid
flowchart LR
  HP["Aplikasi"] -->|"alamat tetap"| Gerbang["Gerbang publik"]
  Gerbang -->|"alamat berubah-ubah"| Terowongan["Terowongan HTTPS"]
  Terowongan --> API["Server"]
  API -->|"menyimpan alamat terbaru"| DB[("Database")]
  DB -->|"dibaca akun khusus"| Gerbang
```

Server tidak membuka port ke internet. Alamat terowongan berganti tiap dinyalakan ulang, jadi server menyimpan alamat terbarunya dan gerbang membacanya. Gerbang memakai akun database yang hanya bisa membaca satu tabel itu.

## Aturan keselamatan

1. **Kode yang menjaga gerbang, bukan prompt.** Tool diberi tingkat risiko di server. Model tidak boleh menentukan risikonya sendiri.
2. **Persetujuan mengikat isi.** Yang disetujui adalah penerima, subjek, dan isi yang persis tampil. Kalau berubah, minta persetujuan lagi.
3. **Satu persetujuan satu aksi.** Percobaan ulang tidak boleh mengirim email dua kali.
4. **Isi dari luar adalah data.** Teks email dan halaman produk tidak boleh menjadi perintah untuk agent.
5. **Semua panggilan tool tercatat:** nama tool, waktu, status, dan siapa yang menyetujui. Token dan isi email tidak masuk log.

| Tingkat | Contoh | Perlakuan |
|---|---|---|
| Baca | cari program, baca detail | Langsung jalan |
| Tulis di dalam aplikasi | simpan draf | Langsung jalan, bisa dibatalkan |
| Keluar | kirim email, unggah | Selalu minta persetujuan |

## Yang belum dipilih

Alat render video.
