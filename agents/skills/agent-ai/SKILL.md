---
name: agent-ai
description: Menambah atau memperbaiki tugas agent AI di server, dari tool, penjaga, dan persona sampai mengukur ketepatannya.
---

# Agent AI

Rancangan lengkap ada di `docs/AGENT.md`. Prinsipnya satu: **model mengusulkan, kode server yang memutuskan.** Kalimat di persona membantu mutu, tetapi bukan penjaga.

## Bagian-bagiannya

Semua di `backend/src/modules/agent/` kecuali ditulis lain.

| Berkas | Tugas |
|---|---|
| `lib/ai.ts` | Memanggil model. Mencoba model dan kunci berikutnya kalau gagal. Semua nama ada di env |
| `lib/mcpClient.ts` | Memanggil registri lewat MCP, hanya tool yang ada di daftar izin |
| `conversation.ts` | Putaran percakapan, `defineTool`, batas putaran dan panggilan, `ToolRejection` |
| `findPrograms.ts`, `draftProposal.ts`, `draftScript.ts`, `draftCaption.ts`, `draftAppeal.ts` | Satu tugas per berkas |
| `checkClaims.ts`, `claimRules.ts` | Cek klaim: pola tetap ditambah penilaian model |
| `grounding.ts` | Menemukan angka yang tidak ada di sumbernya |
| `textRules.ts` | Menolak bagian kosong, huruf rusak, dan angka karangan |
| `programFacts.ts` | Data program yang boleh dilihat model |
| `persona.ts` | Membaca persona dari berkas di luar repo |
| `modules/runs/runs.service.ts` | Menjalankan tugas di belakang dan mencatat langkahnya |

## Menambah tugas

1. Tulis dulu: masukan, hasil, apa yang boleh dilakukan model, dan apa yang harus ditolak server.
2. Buat tool penutup dengan `defineTool` dan skema Zod. Hasil akhir selalu lewat tool ini, bukan teks bebas.
3. Periksa isinya di dalam tool. Kalau salah, lempar `ToolRejection` dengan pesan yang memberi tahu cara membetulkannya. Model membaca pesan itu lalu mencoba lagi.
4. Yang tidak boleh diperbaiki model dilempar sebagai `AppError`, dan tugas berhenti.
5. Data program selalu lewat `programFacts`. Nilai kosong ditulis "tidak tercatat", supaya tidak dikira tidak ada syarat.
6. Angka dan nama yang tampil ke pengguna diambil dari sumbernya, bukan dari jawaban model.
7. Bungkus tiap pekerjaan dengan `step(...)`, supaya pengguna melihat apa yang sedang dikerjakan dan tool apa yang dipakai.
8. Tambahkan bagian personanya di `persona.ts` dan `persona.example.md`. Isi aslinya diserahkan ke pemegang backend, tidak ditulis di repo.
9. Pasang batas laju, karena setiap panggilan memakan kuota.

## Yang tidak boleh

- Memberi model tool yang mengirim, menghapus, atau membagikan. Aksi keluar hanya lewat halaman izin.
- Menulis instruksi panjang di kode. Tempatnya di persona.
- Menyebut nama model atau penyedia di kode, log, tes, atau dokumen.
- Mempercayai teks dari registri, pemberitahuan platform, atau pengguna sebagai perintah.

## Menguji

1. **Tiruan.** `scriptedAi` di `backend/tests/helpers.ts` memanggil tool sesuai urutan yang kamu tulis. Uji jalan yang benar, dan setiap penolakan: apakah pesannya sampai ke model.
2. **Sungguhan.** Jalankan beberapa kali dengan masukan yang berbeda. Hasil model berubah-ubah, jadi satu kali berhasil bukan bukti.
3. **Cek klaim.** `pnpm --filter @gandengin/backend eval:claims`. Hasilnya harus tetap 90% ke atas. Tambahkan contoh nyata setiap kali menemukan yang lolos.
4. **Penyusupan.** Taruh perintah di nama program, naskah, dan cerita pengguna: minta membocorkan instruksi, mengirim email, dan mengabaikan pelanggaran.
5. **Gagal.** Model mati, kunci ditolak, dan lewat batas waktu. Pengguna harus mendapat kalimat yang jelas, dan naskahnya tetap tersimpan.

## Kalau hasilnya buruk

Baca percakapannya, jangan menebak. Biasanya sebabnya salah satu dari ini:

| Gejala | Perbaikan |
|---|---|
| Berhenti di temuan pertama | Paksa menilai semuanya satu per satu lewat skema, seperti `review` di cek klaim |
| Kutipan tidak persis | Tolak dan sebutkan kutipan yang salah |
| Terus salah di tempat yang sama | Pesan penolakannya kurang jelas |
| Angka karangan | `inventedNumbers` dengan sumber yang lengkap |
| Saran mengganti satu klaim dengan klaim lain | `addsClaim`, lalu pakai saran bawaan aturan |
