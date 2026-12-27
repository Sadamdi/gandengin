---
name: uji
description: Menguji aplikasi, APK, dan server dari tes cepat sampai emulator dan pemeriksaan keamanan.
---

# Uji

Mulai dari yang murah, tetapi jangan berhenti di situ.

| Tingkat | Perintah | Menangkap |
|---|---|---|
| Server | `pnpm check` | Tipe, gaya, kontrak, aturan |
| Aplikasi | `flutter analyze && flutter test` di `frontend` | Alur dan keadaan gagal |
| Tampilan | `flutter test tool/layar`, hasil di `build/layar` | Semua layar, terang dan gelap |
| Gerak | `flutter test tool/rekam`, hasil di `build/rekam` | Setiap bingkai animasi |
| APK | Proses `Uji APK` | Pembaruan dari versi lama dan alur lengkap di Android 11 dan 14 |
| Cek klaim | `pnpm --filter @gandengin/backend eval:claims` | Ketepatan model |
| HP sungguhan | Pasang APK | Kamera, pengingat, dan sentuhan |

## Emulator di laptop

```bash
emulator -avd <nama> -port 5580 -no-snapshot -no-audio -gpu host -cores 8 -memory 6144
adb -s emulator-5580 install -r gandengin-<versi>-arm32.apk
```

- Pakai emulator khusus proyek, jangan milik orang lain di komputer itu. Matikan dengan `adb -s emulator-5580 emu kill`.
- Kendalikan lewat `uiautomator dump`, `input tap`, `input text`, dan `screencap`. Semuanya sudah dibungkus di `agents/tools/hp.py`, dan contoh alur penuh ada di `frontend/tool/uji/uji.py`.
- Buka aplikasi dengan `am start` tanpa `-W`, lalu tunggu isi layarnya.
- `uiautomator dump` menunggu layar diam, jadi lambat saat ada animasi. Kursor yang berkedip pun menahannya.

## Server produksi

- Mulai dengan `node agents/tools/uji_server.mjs <alamat>/api/v1 --agent`. Lanjutannya ada di [keamanan](../keamanan/SKILL.md).
- Pakai akun coba, lalu hapus akunnya sesudahnya.
- Uji juga jalur gagal: tanpa token, milik akun lain, masukan rusak, dan permintaan serentak.
- Uji penyusupan perintah ke agent lewat isi program, naskah, dan pesan pengguna.
- Uji batas laju dijalankan paling akhir, karena mengunci jaringan sampai 15 menit.

## Kalau CI emulator gagal

Baca lognya dan tangkapan layar terakhir di Artifacts. Bedakan bug aplikasi dari emulator yang macet. Ulangi sekali untuk gangguan yang jelas; kalau gagal di tempat yang sama, itu bukan kebetulan.
