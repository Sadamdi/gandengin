# Brief untuk desainer

> Sudah dijawab oleh [arah desain](ARAH_DESAIN.md) dan berkas di [`design/`](../../design/README.md), 26 Desember 2026. Tim desain tinggal memeriksa dan memolesnya.

Guidebook melarang pihak di luar tim mengerjakan rancangan antarmuka utama. Desainer layar harus anggota tim yang terdaftar.

## Pengguna dan keadaan

Afiliator yang bekerja sendiri dari HP Android, sering berpindah aplikasi, dan bertanggung jawab atas apa pun yang dikirim agent atas namanya.

## Layar yang dibutuhkan

1. **Beranda:** tugas yang berjalan, keputusan yang menunggu, tenggat.
2. **Cari produk:** niche, hasil, perbandingan, alasan agent.
3. **Detail program:** komisi, syarat, sumber data, tombol buat proposal.
4. **Proposal dan email:** isi yang bisa diubah.
5. **Persetujuan:** penerima, subjek, isi, akibat, tombol setuju, ubah, dan tolak.
6. **Studio:** naskah per adegan, klaim berisiko, aturan rujukan.
7. **Riwayat agent:** tool yang dipanggil, hasil, siapa yang menyetujui.
8. **Akun terhubung:** izin yang diberikan dan tombol putuskan.

Tiap layar butuh keadaan kosong, memuat, gagal, dan tanpa internet.

## Aturan

- Agent jangan hanya berupa ruang chat. Juri harus bisa melihat rencana, tool, dan titik persetujuannya.
- Tombol menyebut aksinya: "Kirim ke Contoh Brand", bukan "OK".
- Status tidak boleh dibedakan dengan warna saja.
- Kontras teks minimal 4,5:1 dan area sentuh minimal 48 dp.
- Data contoh wajib fiktif, termasuk nama brand dan alamat email.
- Komponen mengikuti Material 3 karena aplikasi memakai Flutter.

## Yang diserahkan

- Berkas desain dengan alur utama yang bisa diklik.
- Warna, huruf, jarak, dan radius sebagai variabel. Nilainya nanti masuk `frontend/lib/core/theme/app_theme.dart`.
- Ikon aplikasi dan poster produk.
- Daftar font, ikon, dan gambar beserta lisensinya untuk `docs/ATTRIBUTIONS.md`.

Yang masih dibutuhkan dari tim desain ada di [pembagian tugas](../lomba/PEMBAGIAN_TUGAS.md).
