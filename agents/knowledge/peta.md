# Peta kode

Tempat mencari sesuatu. Aturan susunannya ada di [AGENTS.md](../../AGENTS.md).

## Satu tugas agent, dari sentuhan sampai hasil

| Langkah | Berkas |
|---|---|
| Pengguna menulis tujuan | `frontend/lib/features/runs/start_run.dart` |
| Permintaan dikirim | `frontend/lib/features/runs/data/run_repository.dart`, `core/api/api_client.dart` |
| Alamat tetap diteruskan ke server | `deploy/gateway/api/gateway.js` |
| Tugas dibuat, jawaban langsung kembali | `backend/src/modules/runs/runs.routes.ts`, `runs.service.ts` |
| Model memilih tool | `backend/src/modules/agent/conversation.ts` dan berkas tugasnya |
| Data program | `backend/src/modules/programs/` |
| Langkah tampil di HP | `frontend/lib/features/runs/run_page.dart`, `core/widgets/step_chain.dart` |

## Satu izin

`proposal_page.dart` mengajukan, `approvals.repository.ts` menyalin isi dan menghitung sidik jarinya, `approval_page.dart` menampilkannya, `hook_slider.dart` menerima geseran, lalu `decide` mencocokkan sidik jari dan mencatat pengiriman.

## Aplikasi: `frontend/lib`

| Folder | Isi |
|---|---|
| `core/theme` | Warna, huruf, dan durasi gerak |
| `core/widgets` | Bahan layar bersama. Lihat [animasi](../skills/animasi/SKILL.md) untuk yang bergerak |
| `core/api`, `core/session` | Panggilan server, token, tema, dan perkenalan |
| `core/router.dart` | Semua alamat layar dan pengalihan |
| `core/app_scope.dart` | Repository dan layanan yang dipakai bersama |
| `core/reminders.dart` | Pengingat jadwal tayang |
| `features/home` | Beranda |
| `features/discover` | Cari program, produk sendiri, detail, dan perkiraan komisi |
| `features/runs` | Memberi tugas, melihat langkah, dan riwayat |
| `features/studio` | Naskah, caption, jadwal, mode baca, dan rekam video |
| `features/claims` | Cek caption bebas dan tampilan temuan |
| `features/proposals`, `features/approvals` | Draf email dan izin |
| `features/commissions` | Catatan komisi dan surat banding |
| `features/auth`, `intro`, `account` | Masuk, perkenalan, dan akun |

## Server: `backend/src`

| Folder | Isi |
|---|---|
| `app.ts` | Susunan aplikasi, urutan middleware, dan batas laju |
| `config/env.ts` | Semua env dan pemeriksaannya |
| `contract` | Skema dan daftar endpoint |
| `modules/agent` | Lihat [agent-ai](../skills/agent-ai/SKILL.md) |
| `modules/<fitur>` | Route, aturan, dan database per fitur |
| `lib`, `middleware`, `db` | Bahan bersama |
| `mock` | Server tiruan untuk frontend |

## Tes dan pemeriksaan

| Tempat | Isi |
|---|---|
| `backend/tests` | `contract`, `flow`, `agent`, `ai`, `app`, dan `database` |
| `frontend/test/app_test.dart` | Alur aplikasi dengan `FakeServer` |
| `frontend/tool/layar` | Memotret semua layar |
| `frontend/tool/rekam` | Merekam gerak per bingkai |
| `frontend/tool/uji` | Menguji APK di emulator |
| `agents/tools` | Alat bantu, lihat [daftarnya](../tools/README.md) |

## Dokumen

| Pertanyaan | Baca |
|---|---|
| Fitur ini masuk batas atau tidak? | `docs/product/BRIEF.md` |
| Kenapa warnanya begini? | `docs/design/ARAH_DESAIN.md` |
| Bagaimana agent dijaga? | `docs/AGENT.md` |
| Bentuk jawaban API | `docs/API_CONTRACT.md` |
| Cara memasang server | `docs/DEPLOY.md` |
| Cara merilis | `docs/RELEASE.md` |
| Apa yang sudah dan belum aman | `docs/KEAMANAN.md` |
| Jadwal dan syarat lomba | `docs/lomba/CHECKLIST.md` |
| Teks proposal dan laporan uji | `docs/lomba/sumber/isi.py`, `docs/lomba/sumber/hasil_uji.py` |
| Video demo dan rekaman mentahnya | Halaman rilis, tautannya di `docs/lomba/README.md` |

## Penamaan

Kode aplikasi dan server memakai bahasa Inggris. Komentar, dokumen, teks aplikasi, dan skrip di `design/`, `frontend/tool/`, serta `agents/tools/` memakai bahasa Indonesia.
