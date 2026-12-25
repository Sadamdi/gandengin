# AI lokal di HP

Belum dibuat. Ini rencana untuk model ringan yang berjalan langsung di HP, tanpa internet.

## Keputusan

Agent utama tetap di server. Model di HP hanya mengerjakan tugas teks pendek yang tidak mengirim apa pun keluar.

| Tugas | Di mana | Alasan |
|---|---|---|
| Mencari program, memakai tool, menyusun proposal | Server | Butuh internet dan pemilihan tool yang andal |
| Merapikan kalimat naskah, membuat variasi hook | HP, kalau modelnya terpasang | Pendek, tidak butuh internet, isi naskah tetap di HP |
| Mengirim email | Server, setelah disetujui | Tidak boleh dilakukan model di HP |

Tanpa model, tombolnya memakai server seperti biasa. Jadi HP dengan RAM kecil tidak kehilangan fitur.

## Pilihan yang dibandingkan

| Pilihan | Hasil |
|---|---|
| **Pustaka Flutter untuk menjalankan model, model diunduh pengguna** | Dipilih. Polanya sudah pernah dipakai anggota tim di aplikasi lain, dan APK tetap kecil |
| Mengambil kode aplikasi AI luring yang sudah ada | Tidak. Ditulis untuk Android asli, bukan Flutter, dan fiturnya jauh lebih luas |
| Model dibungkus di dalam APK | Tidak. APK bertambah ratusan MB |
| Melatih model sendiri | Tidak. Waktu dan datanya tidak cukup |

## Syarat perangkat

- Android 11 ke atas dan prosesor 64-bit.
- RAM: cek saat aplikasi berjalan. Model terkecil butuh sekitar 3 GB, yang lebih rapi berbahasa Indonesia sekitar 6 GB. Angka ini dari proyek sebelumnya dan perlu diuji ulang.
- Ukuran unduhan ditampilkan sebelum pengguna setuju, dan bawaannya hanya lewat Wi-Fi.

## Bentuk di aplikasi

```text
lib/core/local_ai/
├── device_check.dart   RAM, prosesor, versi Android
├── local_model.dart    unduh, hapus, muat, dan jawab
└── text_helper.dart    pilih HP atau server
```

- Nama dan alamat unduhan model datang dari `--dart-define`, bukan ditulis di kode: `LOCAL_MODEL_URL`, `LOCAL_MODEL_SHA256`, `LOCAL_MODEL_MIN_RAM_GB`.
- Cocokkan SHA-256 setelah unduhan selesai. Hapus berkasnya kalau berbeda.
- Lepas model dari memori setelah tiga menit tidak dipakai.
- Hasil dari HP diberi label "Dibuat di HP" dan tetap harus melewati cek klaim di server sebelum dipakai.

## Uji kelayakan

Lakukan 27 Desember, maksimal tiga jam, di HP sungguhan. Emulator tidak mewakili kecepatan HP.

1. Pasang pustaka dan satu model terkecil di cabang terpisah.
2. Minta model merapikan lima kalimat naskah berbahasa Indonesia.
3. Catat waktu sampai kata pertama, waktu selesai, RAM, dan jumlah hasil yang layak pakai.

Lanjut kalau semua ini terpenuhi:

- [ ] Kata pertama muncul dalam 5 detik
- [ ] Minimal 3 dari 5 hasil bisa dipakai tanpa diubah
- [ ] Aplikasi tidak tertutup sendiri

Kalau tidak lolos, fitur ini dihentikan dan ditulis sebagai rencana pengembangan di proposal.

## Pembagian

| Tugas | Penanggung jawab |
|---|---|
| Uji kelayakan dan `local_ai/` | @faturrahman82 |
| Layar unduh model dan label hasil | @addid-cloud |
| Cadangan lewat server dan cek klaim | @Sadamdi |

Fitur ini pertama kali dikurangi kalau alur utama terlambat.
