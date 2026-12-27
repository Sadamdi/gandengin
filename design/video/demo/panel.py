"""Teks di samping HP pada video demo, dan gerak kameranya.

Setiap klaim di sini harus cocok dengan kodenya. Waktunya memakai nama langkah di waktu.json.
"""


def alat(nama: str, guna: str) -> str:
    return f"<li><code>{nama}</code><span>{guna}</span></li>"


def tautan(teks: str) -> str:
    return f"<li class='tautan'>{teks}</li>"


VERSI = "0.5.1"
TAHAP = ["Tujuan", "Agen", "Aturan", "Klaim", "Draf", "Izin"]

# (langkah, geser detik, nomor tahap, judul, penjelasan, daftar)
PANEL = [
    ("mulai", 0, 0, "Satu tugas afiliator, dari ide sampai izin",
     "Rani, tokoh contoh, bekerja sendiri dari HP. Satu kalimat promosi yang salah bisa membuat komisinya ditahan.", ""),
    ("ketik", 0, 1, "Rani menyebut tujuannya", "Cukup satu kalimat. Agen memecahnya jadi langkah kerja sendiri.", ""),
    ("agent-cari", 0, 2, "Agen bekerja dengan alat",
     "Model menentukan kata kunci dan memilih alat yang dipanggil. Server menjalankannya.",
     alat("search_programs", "mencari program afiliasi") + alat("get_program", "membuka komisi dan syarat")),
    ("hasil", -0.9, 2, "Pilihan datang dengan alasan",
     "Komisi dan syarat diambil dari data program. Pilihan yang detailnya belum dibuka ditolak server.", ""),
    ("langkah", -0.6, 2, "Empat langkah agen, bisa diperiksa", "Setiap langkah mencantumkan alat yang dipanggil dan hasilnya.",
     alat("search_programs", "2 program ditemukan") + alat("get_program", "dipanggil 2 kali")),
    ("aturan", -0.8, 3, "Rani memilih, dan melihat aturannya",
     "Brand ini melarang janji gratis ongkir. Aturan itu dibawa ke naskah dan cek klaim.", ""),
    ("agent-naskah", 0, 4, "Agen menulis naskah video",
     "Adegannya harus muat di 30 detik. Angka yang tidak ada di data ditolak.", alat("save_script", "menyimpan naskah per adegan")),
    ("naskah", 1.2, 4, "Rani menambah kalimatnya sendiri",
     "“Gratis ongkir ke mana pun.” Terdengar biasa, tetapi melanggar aturan brand.", ""),
    ("periksa", 0, 4, "Agen memeriksa ulang naskah",
     "Pola tetap menangkap frasa yang jelas berisiko. Model menilai konteks dan syarat brand.",
     alat("report_findings", "melaporkan kalimat berisiko")),
    ("temuan", 0, 4, "Ketahuan sebelum tayang",
     "Kalimat, aturan yang dilanggar, dan saran gantinya tampil bersama. Mengubahnya tetap keputusan Rani.", ""),
    ("tulis-profil", -1.2, 5, "Agen menulis email ke brand", "Bahannya hanya data program dan cerita Rani. Hasilnya berupa draf.",
     alat("get_program", "membaca lagi komisi dan syarat") + alat("save_proposal", "menyimpan draf, tidak mengirim")),
    ("proposal", 0, 5, "Rani mengisi penerima",
     "Agen tidak punya alat untuk mengirim. Satu-satunya jalan keluar lewat izin manusia.", ""),
    ("izin", 0, 6, "Berhenti sampai manusia setuju",
     "Penerima, subjek, dan isi dikunci dengan sidik jari SHA&#8209;256. Kalau isinya berubah, izinnya batal.", ""),
    ("tercatat", -0.5, 6, "Izin tercatat untuk satu pengiriman",
     "Di versi ini pengirimannya masih simulasi, dan layarnya mengatakan itu.",
     tautan("<b>gandengin.vercel.app</b>") + tautan("github.com/Sadamdi/gandengin") + tautan("<span>Tim pecut-eyay</span>")),
]  # fmt: skip

# (langkah, geser detik, perbesaran, titik tengah layar dari 0 di atas sampai 1 di bawah)
KAMERA = [
    ("mulai", 0, 1, 0.5),
    ("langkah", 0, 1.5, 0.76), ("langkah", 4.6, 1, 0.5),
    ("aturan", 0, 1.5, 0.62), ("aturan", 3.3, 1, 0.5),
    ("tulis-klaim", -1, 1.45, 0.74), ("periksa", -1.2, 1, 0.5),
    ("temuan", 1.6, 1.5, 0.5), ("temuan", 6.2, 1, 0.5),
    ("izin", 0.4, 1.4, 0.3), ("geser", -1.6, 1.4, 0.8), ("tercatat", -0.6, 1, 0.5),
]  # fmt: skip

GAYA = """
*{margin:0;box-sizing:border-box}
body{width:1920px;height:1080px;background:#0B4B36;color:#FFF5E9;font-family:F;position:relative;overflow:hidden}
.logo{position:absolute;left:96px;top:64px;display:flex;align-items:center;gap:18px;font:800 40px B}.logo img{width:64px;height:64px}
main{position:absolute;left:96px;top:0;width:980px;height:1080px;display:flex;flex-direction:column;justify-content:center}
h1{font:800 80px/1.05 B;letter-spacing:-.015em;text-wrap:balance}
p{font-size:37px;line-height:1.42;color:#CFE6DA;margin-top:30px;max-width:920px}
ul{list-style:none;padding:0;margin-top:40px;display:grid;gap:16px}
li{display:flex;align-items:center;gap:22px;font-size:31px}li span{color:#CFE6DA}.tautan{font-size:37px}
code{font:600 29px Consolas,monospace;background:#FFF5E9;color:#0B4B36;padding:10px 18px;border-radius:12px}
nav{position:absolute;left:96px;bottom:62px;display:flex;gap:12px}
nav i{font:600 25px F;padding:10px 20px;border-radius:12px;color:#8FBBA7;border:2px solid #1F6A50}
nav .kini{background:#FF7A3D;border-color:#FF7A3D;color:#11261D}nav .lewat{color:#FFF5E9;border-color:#3F8A6E}
"""


def halaman(akar, tahap: int, judul: str, isi: str, daftar: str) -> str:
    huruf = akar / "frontend/assets/fonts"
    muka = "".join(
        f"@font-face{{font-family:{nama};font-weight:{tebal};src:url({(huruf / berkas).as_uri()})}}"
        for nama, tebal, berkas in (("B", 800, "BricolageGrotesque-800.ttf"), ("F", 400, "Figtree-400.ttf"), ("F", 600, "Figtree-600.ttf"))
    )
    titik = "".join(
        f"<i class='{'kini' if tahap == i else 'lewat' if i < tahap else ''}'>{nama}</i>" for i, nama in enumerate(TAHAP, 1)
    )
    logo = (akar / "design/aset/logo-di-atas-hijau.svg").as_uri()
    return (
        f"<meta charset=utf-8><style>{muka}{GAYA}</style><div class=logo><img src='{logo}'>Gandengin</div>"
        f"<main><h1>{judul}</h1><p>{isi}</p>{f'<ul>{daftar}</ul>' if daftar else ''}</main><nav>{titik}</nav>"
    )
