"""Memotret diagram arsitektur, alur, dan tabel ke gambar/.

    python docs/lomba/sumber/diagram.py                nama model tidak disebut
    python docs/lomba/sumber/diagram.py "Nama model" <folder>   hanya arsitektur, untuk versi lengkap

Butuh Chrome dan `pip install playwright`.
"""
import subprocess
import sys
from pathlib import Path

from playwright.sync_api import sync_playwright

SINI = Path(__file__).resolve().parent
model, tujuan = (sys.argv[1], Path(sys.argv[2])) if len(sys.argv) == 3 else ("diatur di server", SINI / "gambar")
# (jarak dari atas, tinggi) yang dipotret, supaya tidak ada ruang kosong
batas = {"arsitektur": (10, 545), "alur": (0, 500), "erd": (0, 780)}

isi = {"diagram": (SINI / "diagram.html").read_text(encoding="utf8").replace("{{MODEL}}", model)}
isi["erd"] = subprocess.run([sys.executable, "-X", "utf8", str(SINI / "erd.py")], capture_output=True, text=True, encoding="utf8", check=True).stdout

with sync_playwright() as p:
    peramban = p.chromium.launch(channel="chrome")
    tab = peramban.new_page(viewport={"width": 1120, "height": 1200}, device_scale_factor=2)
    for nama, html in isi.items():
        sementara = SINI / f"{nama}.local.html"  # harus di folder ini supaya hurufnya ditemukan
        sementara.write_text(html, encoding="utf8")
        tab.goto(sementara.as_uri())
        tab.evaluate("document.fonts.ready.then(() => 1)")
        for bagian in ("arsitektur", "alur") if nama == "diagram" else ("erd",):
            if len(sys.argv) == 3 and bagian != "arsitektur":
                continue
            kotak = tab.locator(f"#{bagian}" if nama == "diagram" else "body > svg").bounding_box()
            tab.screenshot(path=str(tujuan / f"{bagian}.png"), full_page=True, clip={**kotak, "y": kotak["y"] + batas[bagian][0], "height": batas[bagian][1]})
            print(tujuan / f"{bagian}.png")
        sementara.unlink()
    peramban.close()
