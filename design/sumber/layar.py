"""Semua layar Gandengin sebagai HTML. `bangun.py` mengubahnya menjadi lapisan FigCraft.

Data di layar fiktif. Atribut `data-ke` menandai titik tekan: "Layar tujuan|gerakan|arah".
"""

import pathlib
import re

from gambar import HIJAU, JINGGA, KRIM, logo, maskot, svg

SINI = pathlib.Path(__file__).resolve().parent
IKON = SINI.parent / "ikon"

TERANG = {
    "latar": "#F3F6F1", "permukaan": "#FFFFFF", "tinta": "#10241C", "redup": "#55675E", "garis": "#D5DFD6",
    "utama": "#0B6B4B", "diUtama": "#FFFFFF", "utamaLembut": "#DDEFE4", "aksi": "#FF7A3D", "diAksi": "#2A1206",
    "aksiLembut": "#FFE7D9", "diAksiLembut": "#7A2E0E", "bahaya": "#B3261E", "bahayaLembut": "#FBE4E1",
    "papan": "#0B4B36", "papanDalam": "#0F5D44", "diPapan": "#FFF6E9", "diPapanRedup": "#B9D6C6",
}
GELAP = {
    "latar": "#0D1512", "permukaan": "#16211C", "tinta": "#EAF2EC", "redup": "#9DB0A5", "garis": "#2C3B33",
    "utama": "#5CC79A", "diUtama": "#06281B", "utamaLembut": "#173A2B", "aksi": "#FF8E58", "diAksi": "#2A1206",
    "aksiLembut": "#3D2416", "diAksiLembut": "#FFC4A3", "bahaya": "#FFB4AB", "bahayaLembut": "#4A1F1B",
    "papan": "#103528", "papanDalam": "#17473A", "diPapan": "#FFF6E9", "diPapanRedup": "#A9C7B7",
}

CSS = """
*{box-sizing:border-box;margin:0}body{margin:0;background:#888;font-family:Figtree}
.layar{position:relative;width:390px;height:844px;overflow:hidden;background:var(--latar);color:var(--tinta);font-size:16px;line-height:24px;margin-bottom:20px}
.isi{padding:0 20px;display:flex;flex-direction:column}.j{font-family:'Bricolage Grotesque';font-weight:800;letter-spacing:-.01em}
.j1{font-size:28px;line-height:34px}.j2{font-size:20px;line-height:26px}.b{font-weight:600}.k{font-size:14px;line-height:20px;color:var(--redup)}.kk{font-size:13px;line-height:18px;color:var(--redup)}
.baris{display:flex;align-items:center}.tumbuh{flex:1;min-width:0}
.tb{height:52px;border-radius:14px;display:flex;align-items:center;justify-content:center;gap:8px;font-weight:700;font-size:16px;background:var(--utama);color:var(--diUtama)}
.tb.aksi{background:var(--aksi);color:var(--diAksi)}.tb.garis{background:transparent;border:1.5px solid var(--garis);color:var(--tinta)}.tb.polos{background:transparent;color:var(--utama)}.tb.krim{background:var(--diPapan);color:#10241C}
.kartu{background:var(--permukaan);border-radius:20px;padding:16px}
.isian{height:52px;border-radius:14px;border:1.5px solid var(--garis);background:var(--permukaan);display:flex;align-items:center;padding:0 14px;gap:10px}
.pil{border-radius:9px;padding:5px 10px;font-size:13px;line-height:18px;font-weight:600;background:var(--utamaLembut);color:var(--utama);display:inline-flex;align-items:center;gap:5px}
.pil.a{background:var(--aksiLembut);color:var(--diAksiLembut)}.pil.n{background:transparent;border:1.5px solid var(--garis);color:var(--redup)}.pil.m{background:var(--bahayaLembut);color:var(--bahaya)}
.papan{background:var(--papan);color:var(--diPapan)}
.nav{position:absolute;left:0;right:0;bottom:0;height:82px;background:var(--permukaan);border-top:1px solid var(--garis);display:flex;padding:10px 8px 0}
.nav>div{flex:1;display:flex;flex-direction:column;align-items:center;gap:4px;font-size:12px;line-height:16px;font-weight:600;color:var(--redup)}.nav>div.on{color:var(--utama)}
.nav .w{width:56px;height:32px;border-radius:12px;display:flex;align-items:center;justify-content:center;position:relative}.nav .on .w{background:var(--utamaLembut)}
.angka{position:absolute;right:6px;top:-2px;min-width:18px;height:18px;border-radius:9px;background:var(--aksi);color:var(--diAksi);font-size:12px;line-height:18px;text-align:center;font-weight:700;padding:0 4px}
.bawah{position:absolute;left:0;right:0;bottom:0;padding:14px 20px 28px;background:var(--latar);display:flex;gap:10px}
.lembar{position:absolute;left:0;right:0;bottom:0;background:var(--permukaan);border-radius:28px 28px 0 0;padding:12px 20px 28px;box-shadow:0 -8px 30px rgba(0,0,0,.18)}
.gagang{width:40px;height:4px;border-radius:2px;background:var(--garis);margin:0 auto 16px}.tutup{position:absolute;inset:0;background:rgba(6,20,14,.55)}
"""


def ik(nama, s=22, warna="currentColor"):
    d = re.findall(r'<path[^>]*?\bd="([^"]+)"', (IKON / f"{nama}.svg").read_text(encoding="utf-8"))
    return f"<svg width={s} height={s} viewBox='0 0 24 24' style='flex:none'>" + "".join(f"<path d='{x}' fill='{warna}'/>" for x in d) + "</svg>"


def kait(suasana, s=120, badan="var(--utama)", tangan="var(--aksi)"):
    return svg(maskot(suasana, badan, tangan), s, 200)


def tanda(s=44, cincin="var(--utama)", latar="var(--latar)"):
    return svg(logo(cincin, "var(--aksi)", latar), s, 96)


def status(warna="var(--tinta)"):
    return f"<div class=baris style='height:44px;padding:0 24px;color:{warna};font-weight:600;font-size:14px'><span class=tumbuh>09.41</span><svg width=24 height=12 viewBox='0 0 24 12'><rect x='0.75' y='0.75' width='20' height='10.5' rx='3' fill='none' stroke='currentColor' stroke-width='1.5'/><rect x='3' y='3' width='13' height='6' rx='1.500' fill='currentColor'/></svg></div>"


def nav(aktif, menunggu=1):
    h = ""
    for n, i in (("Beranda", "home"), ("Cari", "travel_explore"), ("Studio", "movie"), ("Persetujuan", "how_to_reg")):
        a = f"<span class=angka>{menunggu}</span>" if n == "Persetujuan" and menunggu else ""
        tuju = {"Cari": "Cari", "Studio": "Studio", "Beranda": "Beranda", "Persetujuan": "Persetujuan"}[n]
        h += f"<div class='{'on' if n == aktif else ''}' data-ke='{tuju}|dissolve'><div class=w>{ik(i, 24)}{a}</div>{n}</div>"
    return f"<div class=nav>{h}</div>"


def atas(judul, kembali="Beranda", kanan=""):
    return f"<div class=baris style='height:56px;padding:0 12px 0 8px'><div class=baris data-ke='{kembali}|push|right' style='width:48px;height:48px;justify-content:center'>{ik('arrow_back', 24)}</div><div class='j j2 tumbuh'>{judul}</div>{kanan}</div>"


def mata(jenis):
    """Satu mata rantai: selesai, jalan, menunggu."""
    if jenis == "selesai":
        return f"<svg width=32 height=32 viewBox='0 0 32 32'><circle cx='16' cy='16' r='14' fill='var(--utama)'/><path d='M10 16.500l4 4 8 -8.500' fill='none' stroke='var(--diUtama)' stroke-width='3' stroke-linecap='round' stroke-linejoin='round'/></svg>"
    if jenis == "jalan":
        return "<svg width=32 height=32 viewBox='0 0 32 32'><circle cx='16' cy='16' r='12' fill='none' stroke='var(--utamaLembut)' stroke-width='5'/><path d='M16 4a12 12 0 0 1 12 12' fill='none' stroke='var(--utama)' stroke-width='5' stroke-linecap='round'/></svg>"
    return "<svg width=32 height=32 viewBox='0 0 32 32'><circle cx='16' cy='16' r='12' fill='none' stroke='var(--garis)' stroke-width='4'/></svg>"


def langkah(data):
    h = ""
    for i, (jenis, judul, alat, ket) in enumerate(data):
        akhir = i == len(data) - 1
        sambung = "" if akhir else f"<div style='width:6px;border-radius:3px;height:34px;margin:-3px auto;background:{'var(--utama)' if jenis == 'selesai' else 'var(--garis)'}'></div>"
        a = f"<span class=kk>Alat: {alat}</span>" if alat else ""
        h += f"<div style='display:flex;gap:14px'><div style='width:32px'>{mata(jenis)}{sambung}</div><div style='padding-top:4px'><div class=b>{judul}</div><div class=k>{ket}</div>{a}</div></div>"
    return h


# --- Masuk ---


def pembuka():
    return f"<div class=papan style='position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:18px' data-ke='Masuk|dissolve'>{tanda(132, 'var(--diPapan)', 'var(--papan)')}<div class='j' style='font-size:34px;line-height:40px'>Gandengin</div></div>"


def _kepala_masuk(judul, ket, suasana="siap", tinggi=300):
    return f"<div class=papan style='position:absolute;left:0;right:0;top:0;height:{tinggi}px'></div><div style='position:absolute;right:6px;top:{tinggi - 188}px'>{kait(suasana, 190, '#5CC79A')}</div><div style='position:absolute;left:20px;top:64px;color:var(--diPapan)'>{tanda(44, 'var(--diPapan)', 'var(--papan)')}<div class='j j1' style='margin-top:20px;width:215px'>{judul}</div><div style='margin-top:8px;width:200px;font-size:14px;line-height:20px;color:var(--diPapanRedup)'>{ket}</div></div>"


def _isian(label, isi, ikon, kanan="", contoh=True, fokus=False):
    w = "var(--redup)" if contoh else "var(--tinta)"
    b = ";border:2px solid var(--utama)" if fokus else ""
    return f"<div><div class='b' style='font-size:14px;line-height:20px;margin-bottom:6px'>{label}</div><div class=isian style='{b}'>{ik(ikon, 20, 'var(--redup)')}<span class=tumbuh style='color:{w}'>{isi}</span>{kanan}</div></div>"


def masuk():
    return _kepala_masuk("Cari brand, kamu yang memutuskan", "Agent bekerja, tidak ada yang terkirim tanpa izinmu.") + (
        "<div class=isi style='position:absolute;left:0;right:0;top:324px;gap:16px'>"
        + _isian("Email", "nama@email.com", "mail") + _isian("Kata sandi", "Minimal 8 karakter", "lock", ik("visibility", 20, "var(--redup)"))
        + "<div class=tb data-ke='Beranda|push|left'>Masuk</div>"
        + "<div class=tb style='background:var(--utamaLembut);color:var(--utama)' data-ke='Beranda kosong|push|left'>Coba tanpa daftar</div>"
        + "<div class=kk style='text-align:center'>Akun coba berisi ruang kerja kosong dan dihapus setelah 7 hari.</div>"
        + "<div class=baris style='justify-content:center;gap:6px;height:48px'><span class=k>Belum punya akun?</span><span class=b style='color:var(--utama)' data-ke='Daftar|push|left'>Daftar</span></div></div>")


def daftar():
    return _kepala_masuk("Buat akun", "Nama ini dipakai agent saat memperkenalkanmu ke brand.", "selesai", 250) + (
        "<div class=isi style='position:absolute;left:0;right:0;top:274px;gap:16px'>"
        + _isian("Nama yang tampil di proposal", "Nama atau nama akunmu", "person") + _isian("Email", "nama@email.com", "mail")
        + _isian("Kata sandi", "Minimal 8 karakter", "lock", ik("visibility", 20, "var(--redup)"))
        + "<div class=tb data-ke='Beranda kosong|push|left'>Buat akun</div>"
        + "<div class=baris style='justify-content:center;gap:6px;height:48px'><span class=k>Sudah punya akun?</span><span class=b style='color:var(--utama)' data-ke='Masuk|push|right'>Masuk</span></div></div>")


# --- Beranda ---


def _papan_beranda(kalimat, suasana, bawah, tinggi):
    return f"<div class=papan style='position:absolute;left:0;right:0;top:0;height:{tinggi}px;border-radius:0 0 28px 28px'></div><div style='position:absolute;left:0;right:0;top:0;color:var(--diPapan)'>{status('var(--diPapan)')}<div class=baris style='padding:4px 20px 0'>{tanda(36, 'var(--diPapan)', 'var(--papan)')}<span class=tumbuh></span><div data-ke='Riwayat|push|left' class=baris style='width:48px;height:48px;justify-content:center'>{ik('history', 24)}</div><div data-ke='Akun|push|left' class='baris b' style='width:40px;height:40px;border-radius:14px;background:var(--papanDalam);justify-content:center'>R</div></div><div style='padding:10px 20px 0;height:140px;position:relative'><div class='j j1' style='width:225px'>{kalimat}</div><div style='position:absolute;right:8px;top:0'>{kait(suasana, 140, '#5CC79A')}</div></div>{bawah}</div>"


def _tugas(ikon, judul, ket, pil, ke):
    return f"<div class=baris style='gap:12px;height:72px' data-ke='{ke}|push|left'><div class=baris style='width:44px;height:44px;border-radius:14px;background:var(--utamaLembut);color:var(--utama);justify-content:center'>{ik(ikon)}</div><div class=tumbuh><div class=b style='white-space:nowrap;overflow:hidden'>{judul}</div><div class=k>{ket}</div></div>{pil}</div>"


def _tanya(top):
    niche = "".join(f"<span class='pil n' style='height:40px;padding:0 14px;font-size:14px'>{n}</span>" for n in ("Peralatan dapur", "Perawatan kulit", "Olahraga"))
    return f"<div class=isi style='position:absolute;left:0;right:0;top:{top}px;gap:12px'><div class='j j2'>Mau promosi apa hari ini?</div><div class=isian style='height:56px;padding-right:6px' data-ke='Tugas berjalan|push|left'><span class=tumbuh style='color:var(--redup)'>Contoh: alat masak kos</span><div class=baris style='width:44px;height:44px;border-radius:12px;background:var(--utama);color:var(--diUtama);justify-content:center'>{ik('search')}</div></div><div class=baris style='gap:8px;white-space:nowrap'>{niche}</div></div>"


def beranda():
    keputusan = f"<div style='margin:0 20px;background:var(--aksi);color:var(--diAksi);border-radius:20px;padding:16px' data-ke='Detail persetujuan|push|left'><div class=baris style='gap:8px'>{ik('mail', 20)}<span class=b style='font-size:14px;line-height:20px'>Menunggu keputusanmu</span></div><div class='j j2' style='margin-top:6px'>Kirim proposal ke Dapur Nusa</div><div style='font-size:14px;line-height:20px;margin-top:2px'>kerja sama@dapurnusa.example</div></div>".replace("kerja sama@", "kerjasama@")
    return _papan_beranda("Satu email menunggu izinmu", "tunggu", keputusan, 320) + _tanya(378) + (
        "<div class=isi style='position:absolute;left:0;right:0;top:548px'><div class=baris><span class='j j2 tumbuh'>Terakhir dikerjakan</span><span class=b style='color:var(--utama);font-size:14px' data-ke='Riwayat|push|left'>Semua</span></div>"
        + _tugas("travel_explore", "Mencari alat masak kos", "3 program cocok", "", "Hasil pencarian")
        + _tugas("movie", "Naskah Dapur Nusa, 30 detik", "1 kalimat perlu dilihat", "<span class='pil m'>Cek</span>", "Naskah") + "</div>" + nav("Beranda"))


def beranda_kosong():
    ajak = "<div style='margin:0 20px;font-size:14px;line-height:20px;color:var(--diPapanRedup)'>Sebut produknya, agent mencari program afiliasi dan menjelaskan alasannya.</div>"
    return _papan_beranda("Siap digandeng, mulai dari mana?", "siap", ajak, 296) + _tanya(332) + (
        "<div class=isi style='position:absolute;left:0;right:0;top:514px;gap:10px'><div class='j j2'>Terakhir dikerjakan</div><div class=k>Belum ada. Tugas pertama biasanya selesai dalam 15 detik, dan tiap langkahnya bisa kamu lihat.</div></div>" + nav("Beranda", 0))


# --- Cari ---


def _program(nama, kategori, komisi, cookie, larangan, alasan=None):
    al = f"<div style='margin-top:12px;padding:12px;border-radius:14px;background:var(--utamaLembut);font-size:14px;line-height:20px'><span class=b>Alasan agent:</span> {alasan}</div>" if alasan else ""
    return f"<div class=kartu data-ke='Detail program|push|left'><div class=baris style='align-items:flex-start'><div class=tumbuh><div class='j j2'>{nama}</div><div class=k>{kategori}</div></div><div style='text-align:right'><div class='j' style='font-size:26px;line-height:28px;color:var(--utama)'>{komisi}</div><div class=kk>komisi</div></div></div><div class=baris style='gap:6px;margin-top:10px'><span class='pil n'>{cookie}</span><span class='pil n'>{larangan}</span><span class='pil n'>Contoh</span></div>{al}</div>"


def cari():
    pil = "".join(f"<span class='pil {'' if i == 0 else 'n'}' style='height:40px;padding:0 14px;font-size:14px'>{n}</span>" for i, n in enumerate(("Semua", "Peralatan dapur", "Perawatan kulit")))
    return status() + (
        "<div class=isi style='gap:14px;padding-top:8px'><div class='j j1'>Cari program</div>"
        f"<div class=papan style='border-radius:20px;padding:16px;display:flex;gap:12px;align-items:center' data-ke='Tugas berjalan|push|left'><div class=tumbuh><div class='j j2'>Suruh agent mencari</div><div style='font-size:14px;line-height:20px;color:var(--diPapanRedup);margin-top:2px'>Ia membandingkan komisi dan syarat untukmu</div></div>{kait('siap', 84, '#5CC79A')}</div>"
        f"<div class=isian>{ik('search', 20, 'var(--redup)')}<span style='color:var(--redup)'>Telusuri nama atau kategori</span></div><div class=baris style='gap:8px;white-space:nowrap'>{pil}</div>"
        + _program("Dapur Nusa", "Peralatan dapur", "12%", "Cookie 7 hari", "2 larangan") + _program("Saji Cepat", "Peralatan dapur", "8%", "Cookie 14 hari", "1 larangan") + "</div>" + nav("Cari"))


def tugas():
    return status() + atas("Tugas agent", "Cari") + (
        f"<div class=isi><div style='align-self:center;margin:8px 0 4px'>{kait('kerja', 168)}</div><div class='j j1' style='text-align:center'>Mencari alat masak kos</div><div class=k style='text-align:center;margin:4px 0 24px'>Biasanya selesai dalam 15 detik</div>"
        + langkah([("selesai", "Membaca permintaan", None, "Alat masak untuk kamar kos"), ("selesai", "Mencari program", "search_programs", "6 program ditemukan"), ("jalan", "Membaca syarat tiap program", "get_program", "Sedang berjalan"), ("menunggu", "Memilih yang cocok", None, "Belum mulai")])
        + "</div><div class=bawah><div class='tb garis tumbuh' data-ke='Hasil pencarian|smartAnimate'>Tinggalkan, kerjakan di belakang</div></div>")


def hasil():
    return status() + atas("Hasil pencarian", "Cari") + (
        f"<div class=isi style='gap:14px'><div class=baris style='gap:12px'>{kait('selesai', 84)}<div class=tumbuh><div class='j j2'>2 program cocok untuk alat masak kos</div><div class=k>4 langkah, 11 detik</div></div></div>"
        + _program("Dapur Nusa", "Peralatan dapur", "12%", "Cookie 7 hari", "2 larangan", "Wajan dan pancinya memang untuk dapur kecil, dan komisinya paling besar di kategori ini.")
        + _program("Saji Cepat", "Peralatan dapur", "8%", "Cookie 14 hari", "1 larangan", "Wadah bekal cocok untuk anak kos. Masa cookie lebih panjang.")
        + "</div>")


def detail():
    baris = lambda i, t: f"<div class=baris style='gap:12px;min-height:44px'>{ik(i, 20, 'var(--bahaya)')}<span>{t}</span></div>"
    return status() + atas("Detail program", "Hasil pencarian") + (
        "<div class=isi style='gap:16px'><div><span class='pil n'>Contoh, bukan brand asli</span><div class='j j1' style='margin-top:10px'>Dapur Nusa</div><div style='margin-top:4px;color:var(--redup)'>Wajan dan panci untuk dapur kecil.</div></div>"
        "<div class='kartu baris' style='padding:18px 20px'><div class=tumbuh><div class='j' style='font-size:44px;line-height:46px;color:var(--utama)'>12%</div><div class=k>komisi per penjualan</div></div><div style='width:1.5px;height:56px;background:var(--garis)'></div><div style='padding-left:20px'><div class='j' style='font-size:28px;line-height:46px'>7 hari</div><div class=k>masa cookie</div></div></div>"
        "<div><div class='j j2' style='margin-bottom:4px'>Yang dilarang</div>" + baris("block", "Menjanjikan gratis ongkir") + baris("block", "Harga berbeda dari halaman produk") + "</div>"
        f"<div class=baris style='gap:12px;align-items:flex-start'>{ik('info', 20, 'var(--redup)')}<span class=k>Belum diverifikasi. Cek lagi syaratnya di halaman resmi sebelum mendaftar.</span></div></div>"
        "<div class=bawah style='flex-direction:column'><div class=tb data-ke='Buat proposal|slideIn|top'>Buat proposal</div><div class='tb garis' data-ke='Buat naskah|slideIn|top'>Buat naskah video</div></div>")


def buat_proposal():
    return detail() + "<div class=tutup></div>" + (
        "<div class=lembar><div class=gagang></div><div class='j j2'>Ceritakan dirimu ke brand</div><div class=k style='margin:4px 0 14px'>Agent hanya memakai yang kamu tulis di sini. Angka yang tidak ada tidak akan ditambahkan.</div>"
        "<div style='border:2px solid var(--utama);border-radius:14px;padding:12px 14px;height:128px'>Aku membuat video resep murah untuk anak kos, dua kali seminggu di TikTok.</div><div class=kk style='margin:6px 0 16px'>74 dari 1000 huruf</div>"
        "<div class=tb data-ke='Proposal|push|left'>Tulis draf proposal</div></div>")


# --- Proposal dan persetujuan ---

ISI_EMAIL = "Halo tim Dapur Nusa,<br><br>Aku Rani. Aku membuat video resep murah untuk anak kos, dua kali seminggu di TikTok.<br><br>Wajan dan panci kalian pas untuk dapur kecil, dan itu masalah yang sering ditanyakan penontonku. Aku ingin mengulasnya lewat program afiliasi kalian.<br><br>Boleh aku kirim contoh konsep videonya?<br><br>Salam,<br>Rani"


def proposal():
    return status() + atas("Proposal", "Detail program", "<span class='pil n' style='margin-right:8px'>Draf, versi 2</span>") + (
        "<div class=isi style='gap:14px'>" + _isian("Penerima", "kerjasama@dapurnusa.example", "mail", contoh=False) + _isian("Subjek", "Ulasan wajan untuk anak kos", "edit", contoh=False)
        + f"<div><div class=b style='font-size:14px;line-height:20px;margin-bottom:6px'>Isi email</div><div class=kartu style='border:1.5px solid var(--garis);border-radius:14px;height:416px;font-size:15px;line-height:23px'>{ISI_EMAIL}</div></div></div>"
        "<div class=bawah><div class='tb garis' style='width:120px'>Simpan</div><div class='tb tumbuh' data-ke='Detail persetujuan|push|left'>Minta dikirim</div></div>")


def persetujuan():
    kartu = lambda pil, judul, ke, waktu, kls: f"<div class=kartu data-ke='Detail persetujuan|push|left' style='{kls}'><div class=baris>{pil}<span class=tumbuh></span><span class=kk>{waktu}</span></div><div class='j j2' style='margin-top:10px'>{judul}</div><div class=k>{ke}</div></div>"
    return status() + (
        "<div class=isi style='padding-top:8px;gap:12px'><div class='j j1'>Persetujuan</div><div class=k style='margin-bottom:4px'>Email hanya keluar dari sini, setelah kamu setuju.</div>"
        + f"<div style='background:var(--aksi);color:var(--diAksi);border-radius:20px;padding:16px' data-ke='Detail persetujuan|push|left'><div class=baris style='gap:8px'>{ik('hourglass_top', 20)}<span class='b tumbuh' style='font-size:14px;line-height:20px'>Menunggu keputusanmu</span><span style='font-size:13px'>09.38</span></div><div class='j j2' style='margin-top:10px'>Ulasan wajan untuk anak kos</div><div style='font-size:14px;line-height:20px'>kerjasama@dapurnusa.example</div></div>"
        + "<div class='j j2' style='margin-top:12px'>Sudah diputuskan</div>"
        + kartu(f"<span class=pil>{ik('check', 16)}Dikirim, simulasi</span>", "Kerja sama wadah bekal", "halo@sajicepat.example", "Kemarin", "")
        + kartu(f"<span class='pil m'>{ik('close', 16)}Ditolak</span>", "Ulasan tabir surya", "mitra@kulitteduh.example", "24 Des", "") + "</div>" + nav("Persetujuan"))


def _geser(posisi=0, teks="Geser kait untuk mengirim"):
    x = 6 + posisi
    isi = f"<div style='position:absolute;left:0;top:0;bottom:0;width:{x + 58}px;border-radius:18px;background:var(--aksiLembut)'></div>" if posisi else ""
    return (f"<div data-ke='Terkirim|smartAnimate' data-geser=1 style='position:relative;height:68px;border-radius:20px;background:var(--permukaan);border:1.5px solid var(--garis)'>{isi}<div class=b style='position:absolute;left:64px;right:64px;top:21px;text-align:center;font-size:15px;color:var(--redup)'>{teks}</div>"
            "<svg width=52 height=52 viewBox='0 0 52 52' style='position:absolute;right:7px;top:7px'><circle cx='26' cy='26' r='19' fill='none' stroke='var(--utama)' stroke-width='9'/></svg>"
            f"<div style='position:absolute;left:{x}px;top:6px;width:54px;height:54px;border-radius:16px;background:var(--aksi);display:flex;align-items:center;justify-content:center'><svg width=34 height=34 viewBox='0 0 34 34'><path d='M6 9h15a8 8 0 0 1 0 16h-5' fill='none' stroke='var(--diAksi)' stroke-width='5.500' stroke-linecap='round'/></svg></div></div>")


def _surat(tinggi=332):
    return f"<div class=kartu style='padding:0'><div style='padding:14px 16px;border-bottom:1.5px solid var(--garis)'><div class=baris style='height:26px'><span class=k style='width:64px'>Dari</span><span>Gandengin (demo)</span></div><div class=baris style='height:26px'><span class=k style='width:64px'>Kepada</span><span class=b>kerjasama@dapurnusa.example</span></div><div class=baris style='height:26px'><span class=k style='width:64px'>Subjek</span><span class=b>Ulasan wajan untuk anak kos</span></div></div><div style='padding:14px 16px;height:{tinggi}px;font-size:15px;line-height:21px'>{ISI_EMAIL}</div></div>"


def detail_persetujuan(posisi=0, teks="Geser kait untuk mengirim"):
    return status() + atas("Periksa sebelum dikirim", "Persetujuan") + (
        "<div class=isi style='gap:12px'>" + f"<div style='background:var(--aksiLembut);color:var(--diAksiLembut);border-radius:14px;padding:12px 14px;display:flex;gap:10px;font-size:14px;line-height:20px'>{ik('info', 20)}<span>Mode simulasi. Email dicatat terkirim, tapi tidak sampai ke brand.</span></div>"
        + _surat(324) + "<div class=kk style='text-align:center'>Kalau isinya berubah, izin ini batal.</div></div>"
        f"<div class=bawah style='flex-direction:column'>{_geser(posisi, teks)}<div class=baris style='gap:10px'><div class='tb garis tumbuh' data-ke='Tolak|slideIn|top'>Tolak</div><div class='tb garis tumbuh' data-ke='Proposal|push|right'>Ubah isi</div></div></div>")


def geser_setengah():
    return detail_persetujuan(150, "")


def terkirim():
    return status() + (
        f"<div class=isi style='align-items:center;text-align:center;padding-top:88px'>{kait('selesai', 210)}<div class='j j1' style='margin-top:16px'>Izinmu tercatat</div><div style='color:var(--redup);margin-top:8px;width:300px'>Ini simulasi, jadi brand belum menerima apa pun. Mau mengirimnya sungguhan? Buka aplikasi emailmu, isinya sudah terisi.</div></div>"
        f"<div class=bawah style='flex-direction:column'><div class=tb>{ik('mail', 20)}Buka di aplikasi email</div><div class='tb garis' data-ke='Beranda kosong|push|right'>Kembali ke Beranda</div></div>")


def tolak():
    return detail_persetujuan() + "<div class=tutup></div>" + (
        "<div class=lembar><div class=gagang></div><div class='j j2'>Tolak email ini?</div><div class=k style='margin:4px 0 14px'>Proposalnya tetap tersimpan. Kamu bisa mengubah dan mengajukannya lagi.</div>"
        "<div style='border:1.5px solid var(--garis);border-radius:14px;padding:12px 14px;height:84px;color:var(--redup)'>Alasan, boleh dikosongkan</div>"
        "<div class=baris style='gap:10px;margin-top:16px'><div class='tb garis tumbuh' data-ke='Detail persetujuan|dissolve'>Batal</div><div class='tb tumbuh' style='background:var(--bahaya);color:var(--permukaan)' data-ke='Persetujuan|push|right'>Tolak email</div></div></div>")


# --- Studio ---


def studio():
    kartu = lambda judul, ket, pil, lebar: f"<div class=kartu data-ke='Naskah|push|left'><div class='j j2'>{judul}</div><div class=k>{ket}</div><div class=baris style='gap:3px;margin:12px 0'>" + "".join(f"<div style='flex:{l};height:10px;border-radius:4px;background:var(--utama);opacity:{o}'></div>" for l, o in lebar) + f"</div>{pil}</div>"
    return status() + (
        "<div class=isi style='gap:14px;padding-top:8px'><div class='j j1'>Studio</div><div class=k>Naskah video pendek, diperiksa dulu sebelum kamu rekam.</div>"
        + kartu("Dapur Nusa", "30 detik, 4 adegan", f"<span class='pil m'>{ik('warning', 16)}1 kalimat perlu dilihat</span>", [(5, 1), (9, .7), (10, .5), (6, .3)])
        + kartu("Saji Cepat", "45 detik, 5 adegan", f"<span class=pil>{ik('check', 16)}Tidak ada temuan</span>", [(5, 1), (12, .7), (10, .5), (12, .4), (6, .3)])
        + kartu("Kulit Teduh", "20 detik, 3 adegan", f"<span class='pil n'>{ik('refresh', 16)}Berubah, belum diperiksa lagi</span>", [(5, 1), (9, .6), (6, .3)])
        + f"</div><div style='position:absolute;right:20px;bottom:98px;width:174px' class=tb data-ke='Buat naskah|slideIn|top'>{ik('add')}Naskah baru</div>" + nav("Studio"))


def buat_naskah():
    pilih = lambda n, on: f"<div class=baris style='gap:12px;height:52px'><svg width=22 height=22 viewBox='0 0 22 22'><circle cx='11' cy='11' r='9' fill='none' stroke='var(--{'utama' if on else 'garis'})' stroke-width='{6 if on else 2.5}'/></svg><span class={'b' if on else ''}>{n}</span></div>"
    return studio() + "<div class=tutup></div>" + (
        "<div class=lembar><div class=gagang></div><div class='j j2'>Naskah baru</div><div class=b style='font-size:14px;margin-top:14px'>Program</div>" + pilih("Dapur Nusa", 1) + pilih("Saji Cepat", 0) + pilih("Kulit Teduh", 0)
        + "<div class=baris style='margin-top:10px'><span class='b tumbuh' style='font-size:14px'>Lama video</span><span class='j j2' style='color:var(--utama)'>30 detik</span></div>"
        "<div style='position:relative;height:44px'><div style='position:absolute;left:0;right:0;top:19px;height:6px;border-radius:3px;background:var(--utamaLembut)'></div><div style='position:absolute;left:0;width:70px;top:19px;height:6px;border-radius:3px;background:var(--utama)'></div><div style='position:absolute;left:60px;top:10px;width:24px;height:24px;border-radius:12px;background:var(--utama)'></div></div>"
        "<div class=tb style='margin-top:8px' data-ke='Naskah|push|left'>Tulis naskah</div></div>")


def naskah():
    adegan = lambda no, peran, visual, narasi, tanda="", b="": f"<div class=kartu style='{b}'><div class=baris><span class='j j2 tumbuh'>{no}. {peran}</span>{ik('edit', 20, 'var(--redup)')}</div><div class=k style='margin:4px 0 6px'>{visual}</div><div>{narasi}</div>{tanda}</div>"
    temuan = f"<div style='margin-top:12px;padding:12px;border-radius:14px;background:var(--bahayaLembut);font-size:14px;line-height:20px'><div class='baris b' style='gap:6px;color:var(--bahaya)'>{ik('gavel', 18)}Risiko tinggi: menjanjikan hasil</div><div style='margin-top:4px'>Tidak ada bukti masakan pasti tidak lengket.</div><div style='margin-top:4px'><span class=b>Saran:</span> tulis &ldquo;lebih mudah dibersihkan&rdquo;.</div><div class=b style='color:var(--utama);margin-top:8px'>Ubah kalimat</div></div>"
    return status() + atas("Dapur Nusa", "Studio", "<span class='pil m' style='margin-right:8px'>1 temuan</span>") + (
        "<div class=isi style='gap:12px'>" + adegan(1, "Pembuka", "Wajan gosong di wastafel kos", "Tiap masak telur, wajanmu begini?")
        + adegan(2, "Produk", "Wajan kecil di atas kompor portabel", "Ini wajan Dapur Nusa. <span style='background:var(--bahayaLembut);color:var(--bahaya);font-weight:600'>Dijamin tidak pernah lengket.</span>", temuan)
        + adegan(3, "Bukti", "Telur digeser dari wajan ke piring", "Aku coba masak telur tanpa minyak, lihat sendiri.") + "</div>"
        f"<div class=bawah><div class='tb garis tumbuh'>{ik('fact_check', 20)}Periksa lagi</div><div class='tb tumbuh' data-ke='Mode baca|push|left'>{ik('videocam', 20)}Mode baca</div></div>")


def mode_baca():
    return (f"<div style='position:absolute;inset:0;background:#07100C;color:#FFF6E9'>{status('#FFF6E9')}<div class=baris style='padding:0 8px;height:56px'><div class=baris style='width:48px;height:48px;justify-content:center' data-ke='Naskah|push|right'>{ik('close', 24)}</div><span class='tumbuh b' style='text-align:center'>Adegan 2 dari 4</span><span style='width:48px'></span></div>"
            "<div style='padding:40px 24px 0;font-family:\"Bricolage Grotesque\";font-weight:700;font-size:34px;line-height:46px'><div style='opacity:.35'>Tiap masak telur, wajanmu begini?</div><div style='margin-top:32px'>Ini wajan Dapur Nusa. Lebih mudah dibersihkan.</div><div style='margin-top:32px;opacity:.55'>Aku coba masak telur tanpa minyak, lihat sendiri.</div></div>"
            f"<div style='position:absolute;left:20px;right:20px;bottom:36px;display:flex;align-items:center;gap:14px'><div style='width:64px;height:64px;border-radius:20px;background:#FF8E58;color:#2A1206;display:flex;align-items:center;justify-content:center'>{ik('pause', 32)}</div><div class=tumbuh><div style='font-size:14px'>Kecepatan sesuai 30 detik</div><div style='height:6px;border-radius:3px;background:#24332C;margin-top:10px'><div style='width:45%;height:6px;border-radius:3px;background:#5CC79A'></div></div></div></div></div>")


# --- Lainnya ---


def riwayat():
    b = lambda ikon, judul, ket, pil="": _tugas(ikon, judul, ket, pil, "Hasil pencarian")
    return status() + atas("Riwayat agent") + (
        "<div class=isi><div class=k style='margin-bottom:8px'>Semua yang dikerjakan agent atas namamu, lengkap dengan alat yang dipakai.</div><div class='b k'>Hari ini</div>"
        + b("travel_explore", "Mencari alat masak kos", "4 langkah, 11 detik") + b("edit_note", "Proposal Dapur Nusa", "2 langkah, 5 detik") + b("movie", "Naskah Dapur Nusa", "3 langkah, 8 detik")
        + "<div class='b k' style='margin-top:12px'>Kemarin</div>" + b("travel_explore", "Mencari skincare remaja", "Berhenti di langkah 2", "<span class='pil m'>Gagal</span>") + b("edit_note", "Proposal Saji Cepat", "2 langkah, 6 detik") + "</div>")


def akun():
    tema = "".join(f"<div class='baris b' style='flex:1;height:44px;justify-content:center;gap:6px;font-size:14px;border-radius:12px;{'background:var(--utamaLembut);color:var(--utama)' if i == 0 else 'color:var(--redup)'}'>{ik(k, 18)}{n}</div>" for i, (n, k) in enumerate((("Ikut HP", "tune"), ("Terang", "light_mode"), ("Gelap", "dark_mode"))))
    izin = lambda i, t, w="var(--utama)": f"<div class=baris style='gap:10px;min-height:32px;font-size:14px;line-height:20px'>{ik(i, 18, w)}{t}</div>"
    return status() + atas("Akun") + (
        "<div class=isi style='gap:20px'><div class=baris style='gap:14px'><div class='j baris' style='width:60px;height:60px;border-radius:20px;background:var(--utama);color:var(--diUtama);font-size:26px;justify-content:center'>R</div><div><div class='j j2'>Rani</div><div class=k>rani@email.example</div></div></div>"
        f"<div><div class='j j2' style='margin-bottom:10px'>Email pengirim</div><div class=kartu><div class=baris><span class='b tumbuh'>Mode simulasi</span><span class='pil n'>{ik('link_off', 16)}Belum terhubung</span></div><div style='margin-top:10px'>{izin('check', 'Mencatat email yang kamu setujui')}{izin('block', 'Tidak bisa membaca kotak masukmu', 'var(--redup)')}{izin('block', 'Tidak mengirim apa pun ke brand', 'var(--redup)')}</div></div></div>"
        f"<div><div class='j j2' style='margin-bottom:10px'>Tampilan</div><div class='kartu baris' style='padding:6px'>{tema}</div></div>"
        f"<div class=baris style='gap:12px;height:52px' data-ke='Riwayat|push|left'>{ik('history')}<span class='tumbuh b'>Riwayat agent</span>{ik('chevron_right', 22, 'var(--redup)')}</div>"
        f"<div class='tb garis' style='color:var(--bahaya)' data-ke='Masuk|push|right'>{ik('logout', 20)}Keluar</div><div class=kk style='text-align:center'>Gandengin 0.2.0</div></div>")


def gagal():
    return status() + "<div class=isi style='padding-top:8px'><div class='j j1'>Cari program</div></div>" + (
        f"<div class=isi style='align-items:center;text-align:center;padding-top:110px'>{kait('bingung', 190)}<div class='j j2' style='margin-top:12px'>Tidak ada internet</div><div style='color:var(--redup);margin:6px 0 20px;width:280px'>Agent bekerja di server, jadi perlu sambungan. Draf yang sudah tersimpan tetap aman.</div><div class=tb style='width:180px' data-ke='Cari|dissolve'>{ik('refresh', 20)}Coba lagi</div></div>" + nav("Cari", 0))


LAYAR = {
    "Pembuka": pembuka, "Masuk": masuk, "Daftar": daftar, "Beranda kosong": beranda_kosong, "Beranda": beranda, "Cari": cari,
    "Tugas berjalan": tugas, "Hasil pencarian": hasil, "Detail program": detail, "Buat proposal": buat_proposal, "Proposal": proposal,
    "Persetujuan": persetujuan, "Detail persetujuan": detail_persetujuan, "Kait ditarik": geser_setengah, "Terkirim": terkirim, "Tolak": tolak,
    "Studio": studio, "Buat naskah": buat_naskah, "Naskah": naskah, "Mode baca": mode_baca, "Riwayat": riwayat, "Akun": akun, "Tanpa internet": gagal,
}

ALUR = [
    ("Masuk", "Tiga pintu: masuk, daftar, atau coba dulu", ["Pembuka", "Masuk", "Daftar", "Beranda kosong"]),
    ("Mencari program", "Agent bekerja terbuka, tiap langkah dan alatnya terlihat", ["Beranda", "Cari", "Tugas berjalan", "Hasil pencarian", "Detail program"]),
    ("Proposal sampai terkirim", "Tidak ada email keluar sebelum kait ditarik ke cincin", ["Buat proposal", "Proposal", "Persetujuan", "Detail persetujuan", "Kait ditarik", "Terkirim", "Tolak"]),
    ("Studio", "Naskah diperiksa sebelum direkam", ["Studio", "Buat naskah", "Naskah", "Mode baca"]),
    ("Pendukung", "Jejak kerja, pengaturan, dan keadaan gagal", ["Riwayat", "Akun", "Tanpa internet"]),
]


def halaman():
    huruf = (SINI.parent.parent / "frontend" / "assets" / "fonts").as_uri()
    muka = "".join(f"@font-face{{font-family:'{f}';font-weight:{w};src:url('{huruf}/{b}-{w}.ttf')}}" for f, b, ws in (("Bricolage Grotesque", "BricolageGrotesque", (700, 800)), ("Figtree", "Figtree", (400, 500, 600, 700))) for w in ws)
    h = ""
    for gelap, var in ((0, TERANG), (1, GELAP)):
        gaya = ";".join(f"--{k}:{v}" for k, v in var.items())
        h += "".join(f"<div class=layar data-nama='{n}' data-gelap={gelap} style='{gaya}'>{fn()}</div>" for n, fn in LAYAR.items())
    return f"<!doctype html><html lang=id><meta charset=utf-8><title>Layar Gandengin</title><style>{muka}{CSS}</style><body>{h}"
