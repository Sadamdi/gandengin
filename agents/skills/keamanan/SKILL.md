---
name: keamanan
description: Memeriksa keamanan server, agent, APK, dan repo, serta menjaga supaya rahasia tidak ikut terbit.
---

# Keamanan

Hasil uji terakhir dan risiko yang masih ada ditulis di `docs/KEAMANAN.md`. Uji hanya server milik tim, dengan akun coba buatan sendiri, dan tanpa uji beban.

## Sebelum setiap push

```bash
python agents/tools/cek_repo.py --riwayat
```

Alat ini mencari kunci, sandi, alamat IP, atribusi AI, tautan putus, dan nama yang dilarang. Daftar namanya di `agents/knowledge/larangan.local.txt`, satu pola per baris. Berkas itu tidak masuk git; minta isinya ke ketua, atau buat sendiri dari env yang kamu pegang.

Alat ini tidak menangkap semuanya. Baca juga diff-nya.

## Yang harus tetap benar

| Janji | Penjaganya |
|---|---|
| Tidak ada yang terkirim tanpa izin | Hanya `ApprovalRepository.decide` yang mencatat pengiriman |
| Isi yang disetujui sama dengan yang dikirim | Sidik jari SHA-256, dibandingkan lagi dengan proposal saat itu |
| Satu izin untuk satu pengiriman | Kunci baris dan satu transaksi |
| Data orang lain tidak terlihat | Id pemilik di setiap kueri |
| Teks luar tidak menjadi perintah | Tool terbatas, data dipisah dari instruksi |
| Kunci tidak ada di HP | Aplikasi hanya tahu alamat gerbang |

Perubahan yang menyentuh salah satunya wajib punya tes, dan dicoba lewat alamat publik.

## Memeriksa server

1. `node agents/tools/uji_server.mjs <alamat>/api/v1 --agent` untuk fungsi dasar dan pemisahan data antar akun.
2. Coba setiap endpoint baru dengan: tanpa token, token palsu, id milik akun lain, id yang tidak ada, dan kolom tambahan seperti `user_id`.
3. Masukan aneh: karakter NUL, JSON rusak, teks sangat panjang, angka negatif, dan tanggal yang tidak ada. Jawabannya harus 400, tidak pernah 500.
4. Dua permintaan yang sama persis dikirim bersamaan. Hanya satu yang boleh tercatat.
5. Penyusupan perintah ke agent, lihat [agent-ai](../agent-ai/SKILL.md).
6. Batas laju paling akhir, karena mengunci jaringanmu sendiri sampai 15 menit.
7. Hapus semua akun uji lewat `DELETE /me`. Akun coba yang tertinggal hilang sendiri setelah 7 hari.

## Memeriksa APK

APK bisa dibongkar siapa saja. Buka isinya sebagai ZIP dan cari alamat server, kunci, dan `http://`. Yang boleh ada hanya alamat gerbang publik.

## Kalau rahasia terlanjur terbit

1. Ganti kuncinya dulu. Menghapus commit saja tidak cukup, karena salinannya mungkin sudah diambil.
2. Beri tahu ketua. Menulis ulang riwayat dan push paksa hanya dilakukan atas permintaannya.
3. Cari jalan masuknya, lalu tambahkan polanya ke `cek_repo.py`.
