---
name: perbaiki-bug
description: Mencari sebab bug dan memperbaikinya dengan bukti. Pakai sebelum mengubah kode karena ada yang salah.
---

# Perbaiki bug

1. **Ulangi bugnya.** Catat langkah, versi, dan perangkatnya. Kalau tidak terulang, jangan mengubah kode.
2. **Tentukan lapisannya:** aplikasi, gerbang, server, database, model, atau alat ujinya sendiri. Ukur, jangan menebak. Contoh: bandingkan waktu jawab dari laptop dan dari dalam server.
3. **Kecilkan.** Tulis tes sementara dengan beberapa variasi sekaligus, sampai satu perbedaan tersisa.
4. **Curigai tesnya juga.** Pastikan tes bisa menemukan bug itu. Harness aplikasi mematikan animasi, jadi bug gerak hanya terlihat kalau animasinya dinyalakan di tes.
5. **Perbaiki sebabnya**, bukan gejalanya. Cari tempat lain yang memakai pola yang sama.
6. **Kunci dengan tes.** Lepas perbaikannya, tes harus gagal. Pasang lagi, tes harus lulus.
7. Hapus berkas sementara dan catat jebakannya:

```bash
python agents/tools/record_lesson.py "Judul. Sebab dan cara menghindarinya." --tag flutter
```

Contoh nyata: layar izin berkedip hitam sesaat. Penyebabnya dua halaman tanpa `key` yang dianggap Flutter isi yang sama. Bug itu baru ketahuan dari rekaman yang diperiksa per bingkai.
