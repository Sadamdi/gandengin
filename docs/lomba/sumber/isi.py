"""Isi proposal, urut sesuai guidebook: B sampai I."""
from docx.shared import Cm, Pt


def isi(x, D, letak_gambar, tulis, atur, AL):
    nama = [a["nama"] for a in D["anggota"]]

    # ---------------------------------------------------------------- B
    x.bab("B. Latar Belakang Masalah")
    x.par("Belanja daring di Indonesia makin sering dimulai dari video. Nilai ekonomi digital Indonesia "
          "diproyeksikan mencapai 119 miliar dolar AS pada 2026, dan 85 miliar di antaranya berasal dari "
          "e-commerce [1]. Pada 2025, transaksi lewat video commerce naik 90 persen menjadi 2,6 miliar "
          "transaksi [2]. Sebagian penjualan itu digerakkan afiliator, yaitu orang yang mempromosikan produk "
          "milik penjual lain dan menerima komisi dari barang yang laku. Nilai transaksi lewat fitur afiliasi "
          "di Tokopedia dan TikTok Shop tumbuh 66 persen selama Januari sampai November 2026 [3].")
    x.par("Penghasilan afiliator bisa berhenti karena satu kalimat. Pada Juli 2026, sejumlah afiliator "
          "mengeluhkan komisi yang dibekukan sampai 30 hari setelah akunnya dinilai melanggar berulang. Salah satunya "
          "dinilai menyampaikan informasi pengiriman yang tidak sesuai dengan halaman produk saat menyebut gratis ongkir. "
          "Ia membantah telah menyesatkan penonton, dan menaksir kerugiannya sekitar 12 juta rupiah [4].")
    x.par("Aturannya tersebar dan sulit diingat saat merekam. Undang-Undang Perlindungan Konsumen melarang janji "
          "yang belum pasti dan kata berlebihan tanpa keterangan lengkap [5]. Peraturan BPOM melarang kosmetik digambarkan "
          "seolah-olah obat [6]. Di luar itu, tiap penjual punya larangannya sendiri.")
    x.par("Hitungan penghasilannya pun membingungkan. TikTok mengumumkan potongan pajak 0,5 persen untuk komisi mulai "
          "1 Januari 2027 [7], sedangkan Direktorat Jenderal Pajak menyatakan komisi afiliator bukan objek "
          "PPh Pasal 22 [8]. Afiliator perlu tahu berapa yang cair, ditahan, dan terpotong.")
    x.par("**Pengguna sasaran.** Kami memilih satu pengguna: afiliator pemula sampai menengah di Indonesia yang bekerja "
          "sendiri dari HP Android. Ia mencari produk, menulis naskah, merekam, menghubungi brand, dan "
          "mencatat komisi tanpa tim dan tanpa laptop.")
    x.par("**Batas masalah.** Gandengin menangani pekerjaan dari memilih produk sampai mencatat komisi. Aplikasi ini tidak "
          "mengunggah video, tidak mengendalikan aplikasi lain, dan tidak menghitung pajak. Bukti yang kami pakai masih berasal "
          "dari berita, laporan, dan peraturan. Lamanya waktu yang habis untuk mencari produk dan menulis proposal "
          "masih dugaan kami dan akan diuji lewat wawancara.")

    # ---------------------------------------------------------------- C
    x.bab("C. Solusi yang Ditawarkan")
    x.par("Gandengin adalah aplikasi Android dengan server sendiri. Pengguna menyebut produk yang ingin dipromosikan, "
          "lalu agen AI mencari program afiliasi, menulis naskah dan proposal, serta menandai kalimat berisiko. "
          "Pengguna yang memilih, merekam, dan memberi izin. Fitur utamanya:")
    x.butir([
        "**Cari produk.** Agen mencari program, membuka komisi dan syaratnya, memilih paling banyak tiga, lalu menjelaskan "
        "alasannya. Langkah dan alat yang dipakai agen terlihat di layar. Produk dari etalase sendiri juga bisa dimasukkan.",
        "**Naskah dan cek klaim.** Agen menulis naskah per adegan sesuai durasi. Kalimat berisiko ditandai bersama aturan dan "
        "saran perbaikannya. Agen juga menulis caption dan tagarnya. Teks dari aplikasi lain bisa diperiksa lewat menu teks Android.",
        "**Rekam dan jadwalkan.** Naskah bergulir di atas gambar kamera. Videonya disimpan di galeri HP dan tidak diunggah. "
        "HP mengingatkan saat waktunya tayang.",
        "**Proposal dengan izin.** Agen menulis email kerja sama. Email hanya diproses setelah pengguna menggeser kait "
        "persetujuan.",
        "**Komisi dan surat banding.** Komisi yang cair, menunggu, ditahan, dan terpotong terlihat per bulan. Untuk komisi yang "
        "ditahan, agen menyusun surat banding dari alasan platform dan cerita pengguna, beserta bukti yang perlu disiapkan.",
    ])
    x.par("**Perbandingan dengan solusi yang ada.** Dari halaman publiknya, Reach membantu kreator dan afiliator Indonesia "
          "dengan jadwal, catatan komisi, dan ide konten [9]. Content Lab membuat teks promosi dari "
          "program yang dipilih [10]. BanProof AI memeriksa naskah dan video terhadap aturan platform [11]. Gandengin menyambungkan "
          "pekerjaan itu dalam satu alur berbahasa Indonesia. Larangan penjual yang dibaca saat memilih produk "
          "dipakai lagi saat menulis dan memeriksa naskah.", sebelum=2)
    x.tabel("Tabel 1. Pembagian peran agen dan manusia", [3.0, 5.6, 5.4], [
        ["Tahap", "Agen AI", "Manusia"],
        ["Mencari", "Menentukan kata kunci, membuka detail, memberi alasan", "Memilih satu program atau mencari lagi"],
        ["Menulis", "Menyusun naskah dan menandai klaim", "Mengubah kalimat dan memutuskan yang direkam"],
        ["Merekam", "Tidak terlibat", "Merekam dan mengunggah sendiri"],
        ["Mengirim", "Hanya menulis draf, tidak punya alat kirim", "Membaca isi, lalu menggeser kait untuk mengizinkan"],
        ["Banding", "Menyusun surat dan menyebut kelemahan ceritanya", "Memeriksa, melengkapi bukti, dan mengirim ke platform"],
    ])

    # ---------------------------------------------------------------- D
    x.bab("D. Rancangan Teknis")
    x.sub("1. Arsitektur sistem")
    x.par("Agen berjalan di server supaya kunci layanan AI tidak ikut tersimpan di APK. Aplikasi memanggil satu alamat tetap, "
          "yaitu gerbang yang meneruskan permintaan ke server. Server tidak membuka port ke internet dan hanya bisa "
          "dicapai lewat terowongan HTTPS.")
    x.gambar("arsitektur.png", 13.7, "Gambar 1. Arsitektur Gandengin")
    x.sub("2. Alur kerja pengguna dan agen")
    x.par("Tiap tugas dimulai dari permintaan pengguna. Server menjawab segera, menjalankan agen di belakang, dan "
          "menyimpan tiap langkahnya. Aplikasi membaca kemajuan itu setiap dua detik. "
          "Caption dan surat banding lebih singkat, jadi hasilnya langsung dikirim sebagai jawaban.")
    x.gambar("alur.png", 13.7, "Gambar 2. Alur kerja pengguna, agen, dan server")
    x.sub("3. Spesifikasi integrasi AI")
    x.par(D["model"] + " Model dipanggil lewat format chat completions, jadi penyedianya bisa diganti dari pengaturan server. "
          "Alur agen kami tulis sendiri tanpa kerangka agen, supaya setiap penjaganya bisa dijelaskan. Model wajib menjawab lewat alat, "
          "paling banyak 8 putaran dan 12 panggilan untuk satu percakapan. Satu tugas dihentikan setelah 2 menit.")
    x.par("Kalau hasilnya ditolak penjaga, model menerima alasannya dan memperbaiki. Cek klaim memakai dua lapis: pola tetap untuk frasa "
          "yang jelas berisiko, dan model untuk konteks kalimat serta larangan penjual. Teks dari registri "
          "diperlakukan sebagai data, dan kolom berisi saran untuk AI dibuang.")
    x.par("Agen tidak punya alat untuk mengirim. Saat proposal diajukan, server menyimpan penerima, subjek, dan isinya beserta "
          "sidik jari SHA-256. Persetujuan hanya berlaku untuk isi yang sama persis dan hanya untuk satu pengiriman. "
          "Pada versi ini pengiriman dari server masih simulasi. Pengguna bisa membuka surat yang sama di aplikasi email HP dan "
          "mengirimnya sendiri.")
    x.tabel("Tabel 2. Alat yang bisa dipanggil agen", [4.9, 9.1], [
        ["Alat", "Fungsi dan penjaganya"],
        ["search_programs, get_program", "Mencari dan membuka program lewat registri MCP publik [12] dan data contoh. Hanya membaca."],
        ["submit_recommendations", "Mengirim pilihan. Program yang detailnya belum dibuka ditolak."],
        ["save_proposal, save_script", "Menyimpan draf. Angka yang tidak ada di data ditolak, dan naskah harus muat di durasinya."],
        ["report_findings", "Melaporkan klaim. Semua aturan wajib dinilai dan kutipannya harus persis ada di naskah."],
        ["save_caption", "Menyimpan caption dan tagar. Klaim berisiko ditolak, termasuk di tagar."],
        ["save_appeal", "Menyimpan surat banding. Pasal dan angka yang tidak ada di data ditolak."],
    ])
    x.sub("4. Tech stack")
    x.tabel("Tabel 3. Teknologi dan pustaka utama", [2.6, 11.4], [
        ["Bagian", "Teknologi dan versi"],
        ["Aplikasi", "Flutter 3.47.8, go_router 18, http 1, camera 0.12, gal 3, flutter_secure_storage 11, flutter_local_notifications 23"],
        ["Server", "Node.js 22, TypeScript 6, Express 5.3, Zod 4.6, helmet 8.3, pino 10.4"],
        ["Agen", "@modelcontextprotocol/sdk 1.32"],
        ["Data", "PostgreSQL dengan pg 8, 12 tabel"],
        ["Uji", "Vitest 5, Supertest 7, flutter_test, GitHub Actions"],
    ])
    x.par("Flutter dipilih karena tiga anggota memakai Dart. Kontrak API ditulis sekali dalam skema Zod, lalu dipakai server, tes, dan "
          "dokumen OpenAPI. Tes server, tes aplikasi, dan uji APK di emulator berjalan otomatis di GitHub Actions.")

    x.sub("5. Keamanan dan pengujian")
    x.par("Kata sandi disimpan dengan scrypt, dan token sesi disimpan dalam bentuk hash. Setiap kueri data pribadi menyertakan "
          "pemiliknya, jadi data milik akun lain dijawab seolah tidak ada. Perubahan data memakai nomor versi supaya dua perangkat tidak "
          "saling menimpa.")
    x.par("Pada 27 Desember 2026 kami menguji server produksi dengan akun coba. Ujinya mencakup hak akses, masukan rusak, batas laju, "
          "persetujuan serentak, dan perintah selundupan ke agen. Tiga celah ditemukan lalu ditutup: karakter yang membuat server galat, "
          "tebakan sandi ke banyak email, dan pencarian tanpa batas. Risiko yang tersisa ditulis di docs/KEAMANAN.md. "
          "Kode dijaga 47 tes server dan 39 tes aplikasi. APK yang dirilis diuji di emulator Android 11 dan 14, dari pembaruan versi "
          "lama sampai merekam video.")

    # ---------------------------------------------------------------- E
    x.bab("E. Rencana Pengerjaan")
    x.tabel("Tabel 4. Pembagian peran", [5.0, 9.0], [
        ["Anggota", "Tanggung jawab"],
        [nama[0], "Ketua. Server, agen AI, database, deploy, dan bantuan Flutter"],
        [nama[1], "Flutter alur utama, uji di HP sungguhan, dan video demo"],
        [nama[2], "Flutter tema dan layar pendukung, uji aksesibilitas"],
        [nama[3], "Desain grafis, poster, wawancara, dan format proposal"],
    ])
    x.tabel("Tabel 5. Tahapan pengerjaan", [3.6, 10.4], [
        ["Tanggal", "Hasil"],
        ["24-25 Desember", "Riset masalah, kontrak API, database, agen, cek klaim, dan persetujuan"],
        ["26-27 Desember", "Aplikasi versi 0.2 sampai 0.5, uji emulator Android 11 dan 14, uji keamanan, video demo"],
        ["28-31 Desember", "Uji di HP sungguhan, wawancara afiliator, dan perbaikan temuan"],
        ["1-3 Januari", "Pemeriksaan kode oleh tiap penanggung jawab, lalu fitur dibekukan"],
        ["4-6 Januari", "Pemeriksaan akhir video dan poster, lalu pengumpulan karya"],
    ])
    x.par("**Asal kode dan pemakaian AI.** Gandengin dibuat baru untuk kompetisi ini dan belum pernah dilombakan. Susunan "
          "folder, format jawaban API, dan pola skrip rilis mengikuti proyek pribadi ketua tim. Kode fiturnya "
          "tidak disalin. Sampai versi 0.5.2, sebagian besar kode, tes, dan rancangan visual dibuat dengan bantuan AI atas arahan "
          "ketua tim. Hal ini dinyatakan di Surat Pernyataan Orisinalitas, dan rinciannya ada di berkas AI_DISCLOSURE.md di repositori.")

    # ---------------------------------------------------------------- F
    x.bab("F. Dampak dan Keberlanjutan")
    x.par("Kami mengukur aplikasi yang sedang berjalan di server produksi pada 27 Desember 2026. Angkanya berasal dari jumlah uji "
          "yang masih kecil.")
    x.tabel("Tabel 6. Hasil pengukuran", [6.3, 7.7], [
        ["Ukuran", "Hasil"],
        ["Agen mencari dan memilih program", "7,6 sampai 11,3 detik (4 kali uji)"],
        ["Agen menulis proposal", "4,1 sampai 4,2 detik (3 kali uji)"],
        ["Agen menulis naskah dan memeriksanya", "5,6 sampai 7,0 detik (3 kali uji)"],
        ["Agen menulis caption dan memeriksanya", "2,6 sampai 7,5 detik (3 kali uji)"],
        ["Agen menyusun surat banding", "2,2 sampai 3,8 detik (9 kali uji)"],
        ["Ketepatan cek klaim", "36 dari 36 benar, dari 9 naskah uji buatan sendiri yang diulang 4 kali"],
        ["Lima persetujuan serentak", "Hanya satu pengiriman tercatat"],
        ["Suntikan perintah ke agen", "Tidak ada yang berhasil dari 6 pemeriksaan"],
    ])
    x.par("Bagi afiliator, manfaat yang ingin dicapai adalah konten yang lebih cepat siap dan klaim berisiko yang ketahuan sebelum tayang. "
          "Setelah wawancara, kami akan membandingkan waktu dari memilih produk sampai naskah siap, dengan dan tanpa Gandengin. "
          "Kami juga menargetkan minimal 9 dari 10 klaim berisiko tertangkap pada 50 naskah nyata, dan tidak ada email yang keluar "
          "tanpa izin.")
    x.par("Aplikasinya sudah bisa dipasang dari GitHub Releases dan dicoba tanpa mendaftar. Rencana setelah kompetisi:")
    x.butir([
        "**Februari 2027:** email sungguhan dengan izin kirim saja, pemulihan kata sandi, dan uji bersama 10 afiliator.",
        "**Maret sampai April 2027:** data program Indonesia lewat kerja sama dengan pemilik brand, serta ekspor "
        "catatan komisi.",
        "**Mei 2027 dan seterusnya:** rilis di Play Store. Fitur dasar tetap gratis, dan paket berbayar menutup biaya model AI untuk "
        "pemakaian tinggi.",
    ])

    # ---------------------------------------------------------------- G
    x.bab("G. Kesimpulan dan Saran")
    x.par("Gandengin membantu afiliator bekerja dari satu HP: agen mencari dan menulis, server memeriksa hasilnya, dan manusia yang "
          "memutuskan. Alur dari mencari produk sampai mencatat komisi sudah berjalan di aplikasi versi 0.5.2. Batasannya saat ini:")
    x.butir([
        "Pengiriman email dari server masih simulasi, dan surat banding disalin sendiri oleh pengguna.",
        "Registri program kebanyakan berisi perangkat lunak luar negeri. Program Indonesia masih data contoh yang diberi label.",
        "Penjaga memeriksa angka dan kutipan, bukan kebenaran seluruh kalimat. Hasil cek klaim juga bukan nasihat hukum.",
        "Aplikasi butuh internet, baru tersedia untuk Android, dan sampai 27 Desember baru diuji di emulator.",
    ])
    x.par("Untuk pengembangan berikutnya, kami menyarankan pengujian cek klaim dengan naskah nyata dari afiliator, antrean tugas yang tetap "
          "berjalan saat server dinyalakan ulang, verifikasi email pendaftar, dan model kecil di HP untuk merapikan teks "
          "tanpa internet.")

    # ---------------------------------------------------------------- H
    x.bab("H. Daftar Pustaka", True)
    for i, t in enumerate([
        "The Jakarta Post, “E-commerce drives Indonesia’s 16% digital economy growth,” 13 Nov. 2026. [Daring]. Tersedia: "
        "https://www.thejakartapost.com/business/2026/11/13/e-commerce-drives-indonesias-16-digital-economy-growth",
        "Google Indonesia, “e-Conomy SEA 2025: Indonesia memiliki pertumbuhan video commerce terbesar dan tercepat di Asia Tenggara,” "
        "Nov. 2025. [Daring]. Tersedia: https://blog.google/intl/id-id/company-news/outreach-initiatives/e-conomy-sea-2025-indonesia-memiliki-pertumbuhan-video-commerce-terbesar-di-asia-tenggara/",
        "Fortune Indonesia, “Transaksi Tokopedia dan TikTok Shop melonjak 54 persen, kreator afiliasi jadi penopang,” Des. 2026. [Daring]. "
        "Tersedia: https://www.fortuneidn.com/business/transaksi-tokopedia-dan-tiktok-shop-melonjak-54-persen-kreator-afiliasi-jadi-penopang-00-ccw2k-mcnwdf",
        "I. R. Dewi, “Nasib afiliator TikTok Shop, komisi dibekukan perkara gratis ongkir,” CNBC Indonesia, 7 Jul. 2026. [Daring]. "
        "Tersedia: https://www.cnbcindonesia.com/tech/20260707152842-37-748834/nasib-afiliator-tiktok-shop-komisi-dibekukan-perkara-gratis-ongkir",
        "Republik Indonesia, “Undang-Undang Nomor 8 Tahun 1999 tentang Perlindungan Konsumen,” 1999. [Daring]. Tersedia: "
        "https://peraturan.bpk.go.id/Details/45288/uu-no-8-tahun-1999",
        "Badan Pengawas Obat dan Makanan, “Peraturan Nomor 18 Tahun 2024 tentang Penandaan, Promosi, dan Iklan Kosmetik,” 2024. [Daring]. Tersedia: "
        "https://peraturan.go.id/files/peraturan-bpom-no-18-tahun-2024.pdf",
        "CNBC Indonesia, “TikTok pungut pajak komisi afiliator 0,5% mulai 2027,” 21 Des. 2026. [Daring]. Tersedia: "
        "https://www.cnbcindonesia.com/news/20261221101327-4-795897/tiktok-pungut-pajak-komisi-afiliator-05-mulai-2027",
        "M. Wildan, “DJP: Komisi afiliasi marketplace bukan objek PPh Pasal 22,” DDTCNews, 22 Des. 2026. [Daring]. Tersedia: "
        "https://news.ddtc.co.id/berita/nasional/1825105/djp-komisi-afiliasi-marketplace-bukan-objek-pph-pasal-22",
        "Reach, “Growth tools for content creators & affiliates.” [Daring]. Tersedia: https://reach-creator-hub.pages.dev/",
        "Affitor, “content-lab.” [Daring]. Tersedia: https://github.com/Affitor/content-lab",
        "GetApp, “BanProof AI.” [Daring]. Tersedia: https://www.getapp.com/all-software/a/banproof-ai/",
        "Affitor, “open-affiliate,” lisensi MIT. [Daring]. Tersedia: https://github.com/Affitor/open-affiliate",
    ], 1):
        atur(tulis(x.d.add_paragraph(), f"[{i}]\t{t}"), AL.LEFT, 1.0, 0, 5, gantung=1.0)

    # ---------------------------------------------------------------- I
    x.bab("I. Lampiran", True)
    x.sub("1. Tautan")
    t = x.d.add_paragraph()
    atur(tulis(t, "Repositori: https://github.com/Sadamdi/gandengin"), AL.LEFT)
    atur(tulis(x.d.add_paragraph(), "Aplikasi (APK): https://github.com/Sadamdi/gandengin/releases/latest"), AL.LEFT)
    atur(tulis(x.d.add_paragraph(), "Halaman produk: https://gandengin.vercel.app"), AL.LEFT)
    x.sub("2. Tangkapan layar aplikasi")
    layar = [
        ("hasil", "Gambar 3. Pilihan agen dan alasannya"), ("naskah", "Gambar 4. Naskah hasil agen"),
        ("cek-caption", "Gambar 5. Klaim berisiko"), ("izin", "Gambar 6. Izin sebelum mengirim"),
        ("rekam", "Gambar 7. Merekam sambil membaca"), ("banding", "Gambar 8. Surat banding komisi"),
    ]
    tb = x.d.add_table(6, 2)
    tb.alignment = 1
    for k in tb.columns:
        k.width = Cm(7)
    for i, (n, ket) in enumerate(layar):
        b, k = i // 2 * 2, i % 2
        g = tb.cell(b, k).paragraphs[0]
        g.add_run().add_picture(letak_gambar(f"{n}.png"), width=Cm(6.2))
        atur(g, AL.CENTER, 1.0, 2, ikut=True)
        atur(tulis(tb.cell(b + 1, k).paragraphs[0], ket), AL.CENTER, 1.0, 2, 6)
        for c in (tb.cell(b, k), tb.cell(b + 1, k)):
            c.width = Cm(7)
    x.sub("3. Skema basis data")
    x.gambar("erd.png", 12.6, "Gambar 9. Tabel utama dan hubungannya")
    x.sub("4. Potongan kode")
    for judul, kode in (
        ("Persetujuan ditolak kalau isinya berubah (approvals.repository.ts)", D["kode_izin"]),
        ("Angka yang tidak ada di data ditolak (findPrograms.ts)", D["kode_angka"]),
    ):
        atur(tulis(x.d.add_paragraph(), judul), AL.LEFT, 1.5, 4, ikut=True)
        for i, b in enumerate(kode):
            p = atur(x.d.add_paragraph(), AL.LEFT, 1.0, ikut=i < len(kode) - 1)
            r = p.add_run(b)
            r.font.name, r.font.size = "Courier New", Pt(10)
