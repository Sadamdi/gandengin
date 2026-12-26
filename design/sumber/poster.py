"""Membuat poster 1080 x 1350 dari tangkapan layar aplikasi.

Pakai: python design/sumber/poster.py <layar-persetujuan.png> <layar-tugas.png>
"""

import base64
import sys
from pathlib import Path

import segno
from playwright.sync_api import sync_playwright

AKAR = Path(__file__).resolve().parents[2]
TUJUAN = AKAR / "design" / "poster" / "poster.png"
UNDUH = "https://github.com/Sadamdi/gandengin/releases/latest"


def data(path: Path, jenis: str) -> str:
    return f"data:{jenis};base64,{base64.b64encode(path.read_bytes()).decode()}"


def huruf(nama: str, berkas: str, tebal: int) -> str:
    sumber = data(AKAR / "frontend/assets/fonts" / berkas, "font/ttf")
    return f"@font-face{{font-family:{nama};font-weight:{tebal};src:url({sumber})}}"


def html(persetujuan: Path, tugas: Path) -> str:
    logo = data(AKAR / "design/aset/logo-di-atas-hijau.svg", "image/svg+xml")
    kait = data(AKAR / "design/aset/kait-tunggu.svg", "image/svg+xml")
    qr = segno.make(UNDUH, error="m").svg_data_uri(dark="#10241C", light=None, border=0)
    return f"""<!doctype html><html lang="id"><meta charset="utf-8"><title>Poster Gandengin</title><style>
{huruf("Bricolage", "BricolageGrotesque-800.ttf", 800)}
{huruf("Figtree", "Figtree-500.ttf", 500)}
{huruf("Figtree", "Figtree-700.ttf", 700)}
*{{box-sizing:border-box;margin:0}}
body{{width:1080px;height:1350px;overflow:hidden;position:relative;background:#0B4B36;color:#F3F6F1;font:500 27px/1.4 Figtree}}
h1,h2{{font-family:Bricolage;font-weight:800;letter-spacing:-.02em}}
.kepala{{position:absolute;left:72px;top:64px;display:flex;align-items:center;gap:20px}}
.kepala img{{height:72px}}
.kepala b{{font:800 46px Bricolage;letter-spacing:-.02em}}
h1{{position:absolute;left:72px;top:176px;width:900px;font-size:98px;line-height:1}}
h1 em{{font-style:normal;color:#FF7A3D}}
.isi{{position:absolute;left:72px;top:512px;width:430px}}
.isi p{{margin-bottom:26px;color:#CFE3D8}}
.isi strong{{display:block;font-weight:700;color:#F3F6F1;font-size:31px;line-height:1.25}}
.hp{{position:absolute;width:400px;border-radius:44px;border:10px solid #10241C;overflow:hidden;box-shadow:0 30px 60px #0006}}
.hp img{{display:block;width:100%}}
.belakang{{right:-110px;top:470px}}
.depan{{right:178px;top:560px}}
.kait{{position:absolute;right:20px;top:176px;width:220px}}
.bawah{{position:absolute;left:0;right:0;bottom:0;height:236px;background:#F3F6F1;color:#10241C;padding:36px 72px;display:flex;align-items:center;gap:32px}}
.bawah img{{width:164px;height:164px}}
h2{{font-size:42px;line-height:1.1;margin-bottom:8px}}
.bawah p{{font-size:25px;color:#55675E}}
</style><body>
<div class="kepala"><img src="{logo}" alt=""><b>Gandengin</b></div>
<h1>Agent bekerja.<br><em>Kamu</em> yang<br>memutuskan.</h1>
<img class="kait" src="{kait}" alt="">
<div class="isi">
<p><strong>Mencari program</strong>Lengkap dengan alasan dan syaratnya</p>
<p><strong>Menulis proposal</strong>Dari data program, bukan karangan</p>
<p><strong>Menunggu izinmu</strong>Email tertahan sampai kait digeser</p>
<p><strong>Memeriksa naskah</strong>Klaim berisiko ditandai sebelum rekaman</p>
</div>
<div class="hp belakang"><img src="{data(tugas, "image/png")}" alt=""></div>
<div class="hp depan"><img src="{data(persetujuan, "image/png")}" alt=""></div>
<div class="bawah"><img src="{qr}" alt=""><div><h2>Asisten afiliator di HP Android</h2>
<p>Pindai untuk mengunduh. Bisa dicoba tanpa daftar.<br>Tim pecut-eyay, Tech League GDGoC IPB 2026/27</p></div></div>
</body></html>"""


def main() -> None:
    persetujuan, tugas = (Path(p) for p in sys.argv[1:3])
    TUJUAN.parent.mkdir(exist_ok=True)
    with sync_playwright() as p:
        peramban = p.chromium.launch(channel="chrome")
        halaman = peramban.new_page(viewport={"width": 1080, "height": 1350})
        halaman.set_content(html(persetujuan, tugas))
        halaman.evaluate("document.fonts.ready")
        halaman.screenshot(path=str(TUJUAN))
        peramban.close()


if __name__ == "__main__":
    main()
