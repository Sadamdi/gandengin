# Pembagian tugas

Diperbarui 26 Desember 2026. Tanggal masih usulan sampai disepakati tim.

Semua layar, desain, dan backend versi 0.2 sudah jadi supaya tim punya waktu memoles. Tugas di bawah adalah sisanya. Coba dulu APK-nya sebelum mengambil tugas.

| Anggota | Peran utama | Ikut membantu |
|---|---|---|
| @Sadamdi | Seluruh backend dan agent, ketua | Frontend |
| @faturrahman82 | Frontend Flutter, alur utama | Uji APK dan video |
| @addid-cloud | Frontend Flutter, tema dan layar pendukung | Desain grafis |
| @imshinye | Desain grafis: logo, maskot, poster | Wawancara dan proposal |

Guidebook meminta logika inti, antarmuka utama, dan arsitektur dikerjakan tim. Jadi tiap orang harus bisa menjelaskan bagiannya, bukan hanya menjalankannya. Yang dikerjakan AI dicatat di [catatan pemakaian AI](../AI_DISCLOSURE.md).

## @Sadamdi: backend

- [x] 25 Des: [pilihan teknologi](../TECH_STACK.md) disahkan, login dan database berjalan, server aktif di internet
- [ ] 27 Des: baca [rancangan agent](../AGENT.md) dan kodenya sampai bisa menjelaskan tiap penjaga tanpa membuka catatan
- [x] 28 Des: agent mencari program lewat registri MCP dan menjelaskan pilihannya
- [x] 29 Des: agent menyusun proposal dan draf email dari data program
- [x] 30 Des: gerbang persetujuan dan pengiriman mode demo berjalan
- [ ] 30 Des: putuskan perlu akun email asli atau cukup mode demo
- [ ] 30 Des: tambah minimal 10 naskah nyata ke `eval:claims`
- [x] 1 Jan: agent menyusun naskah dan menandai klaim berisiko
- [ ] 2 Jan: bantu [AI lokal](../AI_LOKAL.md) kalau alur utama sudah selesai
- [ ] 4 Jan: tim sudah terdaftar dan Rp79.000 sudah dibayar
- [ ] 6 Jan siang: kumpulkan semua karya

Urutan pengurangan jika terlambat: AI lokal, lalu video sederhana, lalu sambungan email sungguhan (pakai mode demo), lalu penyusunan naskah oleh AI (cek klaim tetap ada). Gerbang persetujuan tidak boleh dikurangi.

## @faturrahman82: alur utama aplikasi

- [ ] 27 Des: pasang APK di HP sungguhan, jalankan alur cari sampai setuju, dan catat yang janggal sebagai issue
- [ ] 28 Des: baca `features/runs`, `features/proposals`, dan `features/approvals` sampai bisa menjelaskan cara persetujuan dikunci
- [ ] 28 Des: coba unduh dan jalankan satu model ringan di HP sungguhan, maksimal tiga jam ([langkah](../AI_LOKAL.md#uji-kelayakan))
- [ ] 30 Des: perbaiki temuan dari HP sungguhan
- [ ] 3 Jan: uji penuh di minimal dua HP berbeda, termasuk HP lama
- [ ] 5 Jan: APK terakhir terbit lewat [panduan rilis](../RELEASE.md)
- [ ] 5 Jan: rekam video demo 90 detik sampai 3 menit

## @addid-cloud: tampilan dan layar pendukung

- [ ] 27 Des: cek semua layar di mode terang dan gelap, bandingkan dengan `design/render`
- [ ] 28 Des: baca `core/theme`, `core/widgets`, dan `features/studio` sampai bisa menjelaskan susunannya
- [ ] 30 Des: poles Studio dan mode baca setelah dicoba merekam video sungguhan
- [ ] 2 Jan: uji dengan ukuran huruf terbesar dan pembaca layar TalkBack
- [ ] 5 Jan: edit video demo

## @imshinye: desain grafis

- [ ] 27 Des: nilai logo, maskot Kait, dan warna. Putuskan dipakai, diubah, atau diganti
- [ ] 28 Des: haluskan logo dan maskot langsung di `design/gandengin-ui.figcraft`
- [ ] 31 Des: 3-5 orang mencoba prototipe atau APK, catat di mana mereka bingung
- [ ] 3 Jan: 3-6 tangkapan layar untuk lampiran proposal
- [ ] 4 Jan: proposal digabung dan diformat sesuai guidebook
- [ ] 5 Jan: poles poster 1080 x 1350 piksel. Rancangannya ada di `design/poster/poster.png`

## Dikerjakan bersama

| Tanggal | Kegiatan | Penanggung jawab |
|---|---|---|
| 25 Des | Sepakati peran, batas fitur, dan kontrak API | @Sadamdi |
| 27 Des | Wawancara 2-3 afiliator dengan [pertanyaan ini](../product/BRAINSTORMING.md#pertanyaan-wawancara), catat tanpa nama dan kontak | @imshinye dan @addid-cloud |
| 31 Des | Coba alur utama dari awal sampai akhir, lalu putuskan video sederhana jadi atau tidak | @Sadamdi |
| 2-3 Jan | Tiap anggota menulis bagian proposal tentang pekerjaannya | @imshinye |
| 3 Jan | Bekukan fitur, setelah itu hanya perbaikan | @Sadamdi |
| 5 Jan | Isi Surat Orisinalitas dan [catatan pemakaian AI](../AI_DISCLOSURE.md) | @Sadamdi |

Jika lolos final, tiap anggota harus bisa menjelaskan bagiannya sendiri. Penguasaan teknis bernilai 25 dari 100.

## Cara kerja

1. Satu tugas satu cabang, lalu buka PR kecil.
2. @faturrahman82 dan @addid-cloud saling memeriksa PR frontend. PR backend diperiksa @addid-cloud.
3. Perubahan kontrak API dikabarkan ke grup sebelum digabung.
4. Tulis kabar singkat di grup tiap malam: yang selesai, yang dikerjakan besok, dan yang menghambat.
5. Kalau terhambat lebih dari dua jam, langsung minta bantuan.
