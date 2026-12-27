"""Ringkasan hasil uji dan usulan fitur, untuk dibaca tim. Cara pakainya sama dengan buat.py."""
from docx import Document
from docx.shared import Cm
from buat import Isi, atur, tulis, AL, KELUAR, PRIBADI, pdf

d = Document()
s = d.sections[0]
s.page_width, s.page_height = Cm(21), Cm(29.7)
s.left_margin = s.right_margin = s.top_margin = s.bottom_margin = Cm(2.5)
x = Isi(d)
L = [5.0, 11.0]
atur(tulis(d.add_paragraph(), "Gandengin: hasil uji dan rencana fitur", 18, True), AL.LEFT, 1.15, 0, 4)
atur(tulis(d.add_paragraph(), "27 Desember 2026, versi 0.5.2"), AL.LEFT, 1.15, 0, 6)

def par(t): atur(tulis(d.add_paragraph(), t), AL.LEFT, 1.15, 0, 6)

def tabel(baris):
    x.tabel("", L, baris)
    kosong = d.tables[-1]._tbl.getprevious()
    kosong.getparent().remove(kosong)
    for br in d.tables[-1].rows:
        for sel in br.cells:
            sel.paragraphs[0].paragraph_format.line_spacing = 1.15


x.bab("Fitur yang diuji")
par("Semua fitur dicoba dari awal sampai akhir di server produksi memakai akun baru. 56 dari 56 pemeriksaan lulus. Aplikasinya juga diuji di emulator Android 11 dan 14. "
    "HP sungguhan belum dicoba.")
tabel([
    ["Fitur", "Hasil"],
    ["Cari program dan komisi", "Berjalan. Kata seperti baju dan gadget tadinya kosong, sekarang ada hasilnya"],
    ["Agent memilih program", "Berjalan, 7,6 sampai 11,3 detik"],
    ["Naskah dan cek klaim", "Berjalan, 5,6 sampai 7,0 detik. Aturan dari produk sendiri ikut diperiksa"],
    ["Proposal dan izin", "Berjalan, juga setelah sinyal putus. Tetap satu pengiriman. Emailnya masih simulasi"],
    ["Produk sendiri", "Berjalan, dan tidak terlihat akun lain"],
    ["Rekam video", "Berjalan di emulator. Perlu dicoba dengan kamera HP sungguhan"],
    ["Catatan komisi", "Berjalan: tambah, ubah, hapus, dan grafik bulanan"],
    ["Surat banding (baru)", "Berjalan, 2,2 sampai 3,8 detik. Pasal dan angka karangan ditolak server"],
    ["Caption dan tagar (baru)", "Berjalan, 2,6 sampai 7,5 detik termasuk cek klaim"],
    ["Jadwal tayang (baru)", "Berjalan. Pengingatnya terdaftar di Android, tetapi bunyinya di HP sungguhan belum dicoba"],
    ["Akun", "Berjalan: daftar, masuk, keluar, akun coba, dan hapus akun"],
])
x.bab("Uji keamanan")
par("58 pemeriksaan hak akses, masukan, gerbang, dan batas laju lulus setelah perbaikan. Enam percobaan menyuntikkan perintah ke agent tidak berhasil. "
    "APK, riwayat git, dan pustaka server tidak memuat kunci bocor atau kerentanan yang tercatat.")
tabel([
    ["Temuan", "Perbaikan"],
    ["Karakter NUL membuat server menjawab galat 500", "Sekarang dijawab sebagai masukan salah"],
    ["Satu jaringan bisa menebak sandi banyak email, juga secara serentak", "Dibatasi 100 percobaan tiap 15 menit"],
    ["Pencarian tanpa login tidak dibatasi", "Dibatasi 120 permintaan tiap menit"],
    ["Kuota agent bisa dihabiskan lewat banyak akun coba", "Dibatasi 60 tugas tiap jam per jaringan"],
])
par("Yang masih terbuka: verifikasi email pendaftar, lupa kata sandi, dan penguncian sertifikat di aplikasi.")
x.bab("Yang dikerjakan berikutnya")
par("Karya dikunci 6 Januari 2027. Sebaiknya tidak ada fitur baru setelah 3 Januari, supaya waktunya cukup untuk uji.")
tabel([
    ["Pekerjaan", "Penanggung jawab dan alasannya"],
    ["1. Uji di HP sungguhan", "Semua anggota. Kamera, pengingat, dan geser kait baru dicoba di emulator"],
    ["2. Wawancara afiliator", "Desain. Proposal masih menulis bahwa lamanya pekerjaan mereka baru dugaan"],
    ["3. Periksa kode", "Tiap penanggung jawab. Guidebook meminta tim memahami logika intinya"],
    ["4. Tanya panitia soal porsi AI", "Ketua. Sebelum surat orisinalitas ditandatangani"],
    ["5. Periksa video demo", "Semua anggota. Video 0.5.2 sudah jadi, direkam di emulator. Rekam ulang di HP kalau sempat"],
])
par("Setelah lomba: email sungguhan, ekspor komisi, lupa kata sandi, dan verifikasi email.")
par("**Tidak disarankan:** unggah otomatis ke TikTok atau Shopee, mengambil data toko tanpa izin, dan menghitung pajak komisi.")

path = KELUAR / ("Gandengin_Hasil Uji dan Rencana Fitur.docx" if PRIBADI else "Gandengin_Hasil-Uji.docx")
d.core_properties.author = "PECUT EYAY"
d.core_properties.comments = ""
d.save(path)
pdf(path)
