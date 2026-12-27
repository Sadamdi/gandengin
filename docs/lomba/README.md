# Berkas lomba

| Berkas | Isi |
|---|---|
| [Proposal](Gandengin_Proposal.pdf) ([DOCX](Gandengin_Proposal.docx)) | Masalah, solusi, rancangan teknis, hasil pengukuran, dan rencana |
| [Hasil uji](Gandengin_Hasil-Uji.pdf) ([DOCX](Gandengin_Hasil-Uji.docx)) | Fitur dan keamanan yang diuji, serta pekerjaan berikutnya |
| [Poster](../../design/poster/poster.png) | 1080 x 1350, QR ke halaman unduhan. Dibuat oleh `design/sumber/poster.py` |
| [Video demo](https://github.com/Sadamdi/gandengin/releases/download/v0.5.2/gandengin-demo.mp4) | 2 menit 39 detik, satu rekaman tanpa potongan. [Naskah dan syaratnya](VIDEO_DEMO.md) |
| [Rekaman mentah](https://github.com/Sadamdi/gandengin/releases/download/v0.5.2/gandengin-demo-mentah.mkv) | Layar emulator sebelum diberi teks |
| [Film promo](https://github.com/Sadamdi/gandengin/releases/tag/v0.4.0) | Lebar, tegak, dan poster bergerak |
| [Checklist](CHECKLIST.md) dan [pembagian tugas](PEMBAGIAN_TUGAS.md) | Jadwal, syarat, dan bobot nilai |

Dokumen di sini adalah versi umum. Nama anggota, NIM, nomor HP, dan nama model AI tidak dicantumkan. Yang dikumpulkan ke panitia adalah versi lengkap, yang disimpan di luar repo bersama surat orisinalitas dan templat panitia.

## Mengubah dokumen

Ubah teksnya di `sumber/isi.py` (proposal) atau `sumber/hasil_uji.py`, bukan di DOCX.

```bash
pip install python-docx playwright
python docs/lomba/sumber/diagram.py     # hanya kalau diagramnya berubah
python docs/lomba/sumber/buat.py
python docs/lomba/sumber/hasil_uji.py
```

Perlu LibreOffice untuk PDF. Versi lengkap memakai perintah yang sama dengan env `LOMBA_DIR`. Isi foldernya dijelaskan di awal `sumber/buat.py`.

Sesudahnya, lihat setiap halaman PDF, lalu jalankan `python agents/tools/cek_repo.py`. Alat itu juga membaca isi DOCX dan PDF.

## Merangkai ulang video demo

Tidak perlu merekam lagi kalau yang berubah hanya teks atau gerak kamera di `design/video/demo/panel.py`.

1. Unduh rekaman mentah ke `frontend/build/demo/mentah.mkv`.
2. Salin `design/video/demo/rekaman/*.json` ke `frontend/build/demo/`.
3. Jalankan `python design/video/demo/rangkai.py`.
