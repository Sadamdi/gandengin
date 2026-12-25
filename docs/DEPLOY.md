# Pasang di server

Alamat server, nama host, dan rahasia tidak ditulis di repo. Pemegang backend menyimpannya sendiri.

## Memasang versi baru

```bash
DEPLOY_HOST=<nama host di ~/.ssh/config> bash deploy/server/deploy.sh
```

Skrip membuat satu berkas `server.js`, mengirimnya, lalu menyalakan ulang layanan. Kalau pemeriksaan kesehatan gagal dalam 15 detik, versi lama dipasang kembali.

Kalau ada migrasi baru, jalankan `db:migrate` ke database produksi sebelum memasang versi baru.

## Memasang di server baru

1. Buat pengguna sistem `gandengin` dan folder `/opt/gandengin`.
2. Isi `/opt/gandengin/.env` dari `backend/.env.example`, dengan `NODE_ENV=production`, `MOCK_API=false`, dan `HOST=127.0.0.1`. Beri izin 600. Salin juga berkas persona ke server dan isi letaknya di `AI_PERSONA_FILE`.
3. Isi `/opt/gandengin/tunnel.env` dengan `TUNNEL_COMMAND`, yaitu perintah terowongan menuju port server.
4. Salin `deploy/server/*.service` ke `/etc/systemd/system/`, lalu aktifkan keduanya.
5. Jalankan `deploy.sh`.

## Gerbang publik

`deploy/gateway/` berjalan sebagai fungsi di hosting web. Semua `/api/*` diarahkan ke `api/gateway.js` dengan sisa alamat di parameter `__path`.

Gerbang butuh satu variabel, `DATABASE_URL`, dari akun yang hanya bisa membaca `service_addresses`:

```sql
create role gerbang login password '<acak>';
grant select on service_addresses to gerbang;
```

Pasang ulang gerbang hanya kalau isi `deploy/gateway/` berubah. Setelah terowongan dinyalakan ulang, alamat publik pulih sendiri. Pada uji 25 Desember 2026 butuh 24 detik.

## Kalau alamat publik tidak menjawab

| Gejala | Periksa |
|---|---|
| 502 lebih dari satu menit | `systemctl status gandengin-tunnel` dan log `gandengin-api` |
| 500 saat login | `DATABASE_URL` di server |
| Panggilan pertama lambat | Wajar, database baru bangun |
