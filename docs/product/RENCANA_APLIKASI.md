# Rencana aplikasi versi 0.2

Ditulis 26 Desember 2026. Isinya hasil pengecekan apa saja yang kurang sampai aplikasi bisa dipasang dan dipakai juri.

## Yang kurang dan cara menutupnya

| Kurang | Kenapa penting | Dikerjakan |
|---|---|---|
| Cara daftar akun | Tanpa ini, hanya pemegang sandi demo yang bisa mencoba APK | `POST /auth/register` |
| Akun coba | Juri tidak perlu mengetik sandi, dan data tiap orang terpisah | `POST /auth/guest`, dihapus otomatis setelah 7 hari |
| Batas pemakaian akun coba | Kunci AI bisa habis dipakai orang iseng | Batas tugas lebih kecil dan batas pembuatan akun per alamat IP |
| Tujuh dari delapan layar | Baru Cari produk yang ada | Semua layar di [arah desain](../design/ARAH_DESAIN.md) |
| Pengiriman email sungguhan | Server baru punya mode demo | Tombol buka aplikasi email HP dengan isi yang sudah disetujui |
| Logo, ikon, huruf, ilustrasi | Masih bawaan Flutter | Folder `design/` |
| Tanda tangan rilis | APK lama memakai kunci debug, jadi tidak bisa diperbarui | Kunci rilis di luar repo |

## Fitur utama

Dibatasi lima, sesuai guidebook.

1. **Cari program.** Agent mencari dan menjelaskan alasannya, lengkap dengan langkah dan alat yang dipakai.
2. **Proposal.** Agent menulis draf dari data program, kamu mengubahnya.
3. **Persetujuan.** Email tidak keluar sebelum kamu menggeser kait. Isi yang disetujui dikunci dengan sidik jari.
4. **Studio.** Naskah video per adegan dan pemeriksaan klaim berisiko.
5. **Mode baca.** Naskah berjalan di layar saat merekam.

## Belum termasuk

Kirim email dari server lewat akun asli, video otomatis, dan AI lokal di HP. Ketiganya tidak ditampilkan sebagai menu.
