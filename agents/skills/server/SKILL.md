---
name: server
description: Memasang versi baru server, menjalankan migrasi, dan menjaga rahasianya.
---

# Server

Langkahnya ada di `docs/DEPLOY.md`. Alamat, nama host, dan env ada di berkas lokal pemegang backend, tidak di repo.

1. `pnpm check` lulus.
2. Migrasi baru dijalankan ke database pengembangan dulu, lalu produksi, sebelum kode barunya dipasang. Migrasi harus tetap cocok dengan versi lama.
3. `DEPLOY_HOST=<nama host> bash deploy/server/deploy.sh`. Kalau pemeriksaan kesehatan gagal, versi lama dipasang kembali.
4. Buktikan yang terpasang memang versi baru: panggil endpoint yang berubah lewat alamat publik, bukan hanya dari server. `node agents/tools/uji_server.mjs <alamat publik>/api/v1` memeriksa dasarnya.
5. Gerbang dan halaman web hanya dipasang ulang kalau `deploy/gateway/` berubah, lihat [web](../web/SKILL.md).

## Rahasia

- Server dimasuki dengan kunci SSH, bukan kata sandi.
- Jangan menampilkan isi env di terminal, log, atau obrolan. Cukup nama variabel atau label kuncinya.
- Persona agent dibaca dari berkas di luar repo lewat `AI_PERSONA_FILE`.
- Sebelum menghapus data produksi, tampilkan dulu jumlah dan isinya.
