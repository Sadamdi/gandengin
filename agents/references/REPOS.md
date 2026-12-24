# Repo referensi

Dibaca 24 Desember 2026 dari README dan data GitHub. Kodenya belum dijalankan, kecuali layanan OpenAffiliate yang sudah dicoba. Lisensi bisa berubah, jadi cek lagi sebelum memakai.

## Dari Adam

| Repo | Lisensi | Isi | Pakai untuk |
|---|---|---|---|
| [affiliate-skills](https://github.com/Affitor/affiliate-skills) | MIT | Lebih dari 50 skill afiliasi, dari riset sampai analitik | Susunan tugas agent dan panduan kepatuhan. Paling dekat dengan produk kita |
| [open-affiliate](https://github.com/Affitor/open-affiliate) | Tidak terdeteksi | Registri program dengan MCP dan REST | Pakai layanannya. Jangan salin kodenya |
| [content-lab](https://github.com/Affitor/content-lab) | MIT | Pilih program lalu buat konten dengan 10 formula | Alur dari program ke naskah |
| [AffilAIte](https://github.com/srikargg/AffilAIte) | Tidak ada | Penilaian produk dengan Gemini | Ide saja. Jangan salin kodenya |
| [MakeMoneyWithAI](https://github.com/garylab/MakeMoneyWithAI) | MIT | Daftar proyek AI | Mencari pembanding |
| [awesome-ad-video-prompts](https://github.com/LichAmnesia/awesome-ad-video-prompts) | CC BY 4.0 | Contoh prompt video iklan | Boleh dipakai dengan mencantumkan sumber |
| [OpenAdKit](https://github.com/IamRamgarhia/OpenAdKit-Open-Source-AI-Marketing-Tool) | MIT | Pembuat dan penilai iklan | Profil brand dan penilaian naskah |
| [novoads/agent-skills](https://github.com/novoads/agent-skills) | MIT | Skill video iklan, memakai API berbayar | Pola menampilkan perkiraan biaya sebelum jalan |
| [cutagent](https://github.com/rishidandu/cutagent) | MIT | Tautan produk menjadi storyboard dan video, memakai fal.ai | Susunan adegan Hook, Reveal, Proof, CTA |
| [mangosqueezy](https://github.com/cluwise/mangosqueezy) | AGPL-3.0 | Agent untuk bisnis yang mencari afiliator | Pembanding saja. Menyalin kodenya membawa kewajiban AGPL |

## Kontrol Android

| Sumber | Lisensi | Cara kerja | Penilaian |
|---|---|---|---|
| [hao-cyber/phone-mcp](https://github.com/hao-cyber/phone-mcp) | Apache-2.0 | Komputer mengendalikan HP lewat ADB: telepon, SMS, kontak, layar, aplikasi | Bisa untuk alat uji atau pengembangan nanti. Belum cocok untuk pengguna akhir karena butuh USB debugging dan komputer |
| [PhoneMCP](https://www.phone-mcp.com/) | Produk tertutup | Mengirim SMS dari nomor sendiri lewat ChatGPT atau Claude | Referensi pola saja. SMS massal berisiko menjadi spam |
| [android-phone-mcp](https://github.com/droiddesk-cloudphone/android-phone-mcp) | MIT | Aksesibilitas Android lewat Wi-Fi | Prototipe awal dan belum diaudit. Pakai HP uji |
| [phone-harness/mcp](https://github.com/phone-harness/mcp) | MIT | HP dan emulator di cloud | Bisa untuk pengujian, butuh akun |

Versi lomba cukup memakai kemampuan resmi Android dari Flutter: kamera, bagikan, dan kalender. Tool kendali layar masuk rencana setelah alur utama stabil. Jika dikerjakan, mulai dari aksi baca, batasi aplikasi yang boleh disentuh, dan minta persetujuan untuk telepon, SMS, serta unggahan.

## Tambahan

| Repo | Lisensi | Pakai untuk |
|---|---|---|
| [google_workspace_mcp](https://github.com/taylorwilsdon/google_workspace_mcp) | MIT | Gmail dan Kalender |
| [kinocut](https://github.com/KyaniteLabs/kinocut) | Apache-2.0 | Edit video dengan FFmpeg, memeriksa hasil, dan meminta persetujuan |
| [hyperframes](https://github.com/heygen-com/hyperframes) | Apache-2.0 | Merender video dari HTML |
| [banproof-mcp](https://github.com/Media-Studios/banproof-mcp) | MIT | Pola pemeriksaan naskah |
| [crevideo-reach](https://github.com/crevideo/crevideo-reach) | MIT | Pembanding dari sisi penjual |
| [Box](https://github.com/jegly/Box) | Apache-2.0 | Model lokal di Android, untuk nanti |

## Cara memakai

1. Jangan memasukkan seluruh repo luar ke sini.
2. Cek berkas LICENSE pada commit yang dipakai.
3. Catat nama, commit, lisensi, dan bagian yang dipakai di `docs/ATTRIBUTIONS.md`.
4. Jangan menjalankan skrip pasang sebelum dibaca.
