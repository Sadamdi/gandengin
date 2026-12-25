"""Membangun design/gandengin-ui.figcraft dari layar.py.

    pip install playwright
    python design/sumber/bangun.py            # ukur layar, bangun berkas, gambar ulang PNG
    python design/sumber/bangun.py --lewati-ukur

Chrome hanya dipakai untuk mengukur letak. Hasilnya lapisan FigCraft asli yang bisa disunting.
"""

import json
import os
import pathlib
import subprocess
import sys
import tempfile

import gambar
from layar import ALUR, GELAP, LAYAR, TERANG, halaman

SINI = pathlib.Path(__file__).resolve().parent
DESAIN = SINI.parent
FIGCRAFT = os.environ.get("FIGCRAFT_CLI", r"C:\Program Files\ArtCraft\FigCraft\figcraft-cli.exe")
SEMENTARA = pathlib.Path(tempfile.gettempdir()) / "gandengin-desain"
GAYA_HURUF = {400: "Regular", 500: "Medium", 600: "SemiBold", 700: "Bold", 800: "ExtraBold"}
JUDUL, BADAN = "Bricolage Grotesque", "Figtree"
L, T = 390, 844
UJUNG = {"butt": "none", "round": "round", "square": "square"}


def ukur():
    from playwright.sync_api import sync_playwright

    berkas = SEMENTARA / "layar.html"
    berkas.write_text(halaman(), encoding="utf-8")
    with sync_playwright() as p:
        peramban = p.chromium.launch(channel="chrome")
        tab = peramban.new_page(viewport={"width": 420, "height": 900})
        tab.goto(berkas.as_uri())
        tab.evaluate("document.fonts.ready.then(() => 1)")
        hasil = tab.evaluate((SINI / "ukur.js").read_text(encoding="utf-8"))
        (SEMENTARA / "layar.json").write_text(json.dumps(hasil), encoding="utf-8")
        peramban.close()
    for h in hasil:
        for pesan in h["luber"]:
            print("Isi melebihi tempatnya:", pesan)
    return hasil


# Simpul dikumpulkan dulu, supaya satu bingkai utuh dibuat dalam satu perintah.
langkah, semua = [], []


def simpul(jenis, induk, x, y, **isi):
    n = {"type": jenis, "x": x, "y": y, **isi, "_no": len(semua)}
    semua.append(n)
    if induk is None:
        langkah.append({"command": "node.create", "params": n})
    else:
        induk.setdefault("children", []).append(n)
    return n


def bingkai(induk, x, y, w, h, nama, fill, sudut=0, klip=True):
    return simpul("frame", induk, x, y, width=w, height=h, name=nama, props={"fill": fill or "none", "clip": klip, "cornerRadius": sudut})


def tulis(induk, x, y, teks, ukuran, warna, tebal=400, huruf=BADAN, tinggi=None, lebar=None, op=1, ls=0):
    props = {"fill": warna, "fontFamily": huruf, "fontStyle": GAYA_HURUF[tebal], "fontSize": ukuran}
    if tinggi:
        props["lineHeight"] = tinggi
    if op < 1:
        props["opacity"] = op
    if ls:
        props["letterSpacing"] = round(ls, 2)
    n = {"text": teks, "name": teks[:30], "props": props}
    if lebar:
        n["width"] = lebar
    return simpul("text", induk, x, y, **n)


def kotak(induk, x, y, w, h, fill, sudut=0, nama="Kotak"):
    return simpul("rectangle", induk, x, y, width=w, height=h, name=nama, props={"fill": fill or "none", "cornerRadius": sudut})


def lapis(induk, e):
    if e["t"] == "t":
        return tulis(induk, e["x"], e["y"], e["s"], e["size"], e["fill"], e["weight"], e["font"], e["h"], op=e["op"], ls=e["ls"])
    props = {"fill": e.get("fill") or "none"}
    if e.get("stroke") and e.get("sw"):
        props.update(stroke=e["stroke"], strokeWeight=e["sw"], strokeAlign="center")
        if e["t"] == "p":
            props.update(strokeCap=UJUNG[e.get("cap", "butt")], strokeJoin="round")
    elif not e.get("fill"):
        return None
    if e.get("op", 1) < 1:
        props["opacity"] = e["op"]
    if e.get("r"):
        props["cornerRadius"] = e["r"]
    if e.get("bayang"):
        props["effects"] = [{"type": "dropShadow", "offset": [0, -8], "radius": 30, "color": "#0000002E"}]
    if e["t"] == "p":
        ukuran = {k: e[a] for k, a in (("width", "w"), ("height", "h")) if e[a] > 0.05}
        return simpul("vector", induk, e["x"], e["y"], path=e["d"], name="Vektor", props=props, **ukuran)
    return simpul("ellipse" if e["t"] == "o" else "rectangle", induk, e["x"], e["y"], width=e["w"], height=e["h"], name="Lingkaran" if e["t"] == "o" else "Kotak", props=props)


def halaman_baru(nama):
    n = {"_no": len(semua)}
    semua.append(n)
    langkah.append({"command": "page.add", "params": {"name": nama}, "_no": n["_no"]})


def gambar_svg(induk, isi, x, y, skala):
    """Menaruh SVG dari gambar.py memakai ukuran hasil hitung, bukan peramban."""
    import re

    for tag in re.findall(r"<(circle|ellipse|path)\s([^>]*)/>", isi):
        a = dict(re.findall(r'([\w-]+)="([^"]*)"', tag[1]))
        props = {"fill": a.get("fill", "#000000")}
        if a.get("stroke"):
            props.update(stroke=a["stroke"], strokeWeight=float(a["stroke-width"]) * skala, strokeAlign="center", strokeCap=UJUNG[a.get("stroke-linecap", "butt")], strokeJoin="round")
        if tag[0] == "path":
            simpul("vector", induk, x, y, path=skalakan(a["d"], skala), name="Vektor", props=props)
        else:
            rx, ry = (float(a["r"]),) * 2 if tag[0] == "circle" else (float(a["rx"]), float(a["ry"]))
            simpul("ellipse", induk, x + (float(a["cx"]) - rx) * skala, y + (float(a["cy"]) - ry) * skala, width=2 * rx * skala, height=2 * ry * skala, name="Lingkaran", props=props)


def skalakan(d, s):
    """Mengalikan angka pada path. Bendera busur (0 atau 1) dan sudutnya tidak ikut dikalikan."""
    import re

    hasil = []
    for perintah, isi in re.findall(r"([A-Za-z])([^A-Za-z]*)", d):
        angka = [float(v) for v in re.findall(r"-?\d*\.?\d+", isi)]
        if perintah in "Aa":
            angka = [v if i % 7 in (2, 3, 4) else v * s for i, v in enumerate(angka)]
        else:
            angka = [v * s for v in angka]
        hasil.append(perintah + " ".join(f"{v:.3f}".rstrip("0").rstrip(".") for v in angka))
    return "".join(hasil)


def fondasi():
    f = bingkai(None, 0, 0, 1600, 1560, "Fondasi", TERANG["latar"])
    gambar_svg(f, gambar.logo(latar=TERANG["latar"]), 60, 50, 1.9)
    tulis(f, 260, 70, "Gandengin", 84, TERANG["tinta"], 800, JUDUL)
    tulis(f, 264, 176, "Cincin adalah agent, kait adalah kamu. Jingga hanya muncul saat kamu harus memutuskan.", 22, TERANG["redup"], 400, lebar=900)
    ikon = bingkai(f, 1330, 60, 200, 200, "Ikon aplikasi", gambar.HIJAU, 46)
    gambar_svg(ikon, gambar.logo(gambar.KRIM, gambar.JINGGA, gambar.HIJAU), 34, 28, 1.42)
    y = 320
    for judul, token in (("Warna, terang", TERANG), ("Warna, gelap", GELAP)):
        tulis(f, 60, y, judul, 28, TERANG["tinta"], 800, JUDUL)
        for i, (nama, warna) in enumerate(token.items()):
            x, yy = 60 + (i % 9) * 166, y + 52 + (i // 9) * 134
            kotak(f, x - 1, yy - 1, 152, 76, TERANG["garis"], 15, "Tepi")
            kotak(f, x, yy, 150, 74, warna, 14, nama)
            tulis(f, x, yy + 80, nama, 16, TERANG["tinta"], 600)
            tulis(f, x, yy + 100, warna, 14, TERANG["redup"])
        y += 340
    tulis(f, 60, y, "Huruf", 28, TERANG["tinta"], 800, JUDUL)
    tulis(f, 60, y + 50, "Kirim proposal ke Dapur Nusa", 40, TERANG["tinta"], 800, JUDUL)
    tulis(f, 60, y + 106, "Judul: Bricolage Grotesque ExtraBold 28, 20", 16, TERANG["redup"])
    tulis(f, 800, y + 58, "Komisi 12%, masa cookie 7 hari", 28, TERANG["tinta"], 500)
    tulis(f, 800, y + 106, "Isi: Figtree 16, 14, 13", 16, TERANG["redup"])
    y += 170
    tulis(f, 60, y, "Kait, keadaan agent", 28, TERANG["tinta"], 800, JUDUL)
    for i, s in enumerate(gambar.MATA):
        gambar_svg(f, gambar.maskot(s), 50 + i * 300, y + 40, 1.05)
        tulis(f, 124 + i * 300, y + 252, {"siap": "Siap", "kerja": "Bekerja", "tunggu": "Menunggu", "selesai": "Selesai", "bingung": "Bingung"}[s], 18, TERANG["tinta"], 600)


def papan_alur(layar):
    indeks = {(h["nama"], h["gelap"]): h for h in layar}
    halaman_baru("Layar per alur")
    y = 0
    for no, (judul, ket, nama) in enumerate(ALUR, 1):
        w = 120 + len(nama) * L + (len(nama) - 1) * 60
        f = bingkai(None, 0, y, w, 2 * T + 330, f"Alur {no}", "#DFE7DF")
        tulis(f, 60, 40, f"{no}. {judul}", 48, TERANG["tinta"], 800, JUDUL)
        tulis(f, 60, 104, ket, 24, TERANG["redup"])
        for i, n in enumerate(nama):
            x = 60 + i * (L + 60)
            tulis(f, x, 164, n, 20, TERANG["tinta"], 600)
            for gelap in (0, 1):
                h = indeks[(n, gelap)]
                g = bingkai(f, x, 204 + gelap * (T + 40), L, T, n + (" (gelap)" if gelap else ""), h["fill"], 32)
                for e in h["isi"]:
                    lapis(g, e)
        y += 2 * T + 430


def prototipe(layar):
    halaman_baru("Prototipe")
    papan = {}
    terang = [h for h in layar if not h["gelap"]]
    for i, h in enumerate(terang):
        g = papan[h["nama"]] = bingkai(None, (i % 6) * (L + 110), (i // 6) * (T + 140), L, T, h["nama"], h["fill"])
        for e in h["isi"]:
            lapis(g, e)
    for h in terang:
        for t in sorted(h["tekan"], key=lambda t: -t["w"] * t["h"]):
            tuju, gerak, *arah = t["ke"].split("|")
            if tuju not in papan:
                raise SystemExit(f"Tujuan tidak ada: {h['nama']} ke {tuju}")
            if tuju == h["nama"]:
                continue
            r = kotak(papan[h["nama"]], t["x"], t["y"], t["w"], t["h"], "#FFFFFF01", nama=f"Tekan: {tuju}")
            for pemicu in ["onClick"] + ["onDrag"] * t["geser"]:
                langkah.append({"command": "proto.interaction.add", "params": {
                    "id": r, "trigger": {"type": pemicu}, "action": {"type": "navigate", "dest": papan[tuju]},
                    "transition": {"type": gerak, **({"direction": arah[0]} if arah else {})}, "durationMs": 260, "easing": "easeOut"}})


def nomori():
    """FigCraft memberi nomor sesuai urutan pembuatan, mulai dari 2 karena 1 dipakai halaman pertama."""
    nomor, berikut = {}, 2

    def telusur(n):
        nonlocal berikut
        nomor[n.pop("_no")] = berikut
        berikut += 1
        for a in n.get("children", []):
            telusur(a)

    acuan = [(s["params"]["id"]["_no"], s["params"]["action"]["dest"]["_no"]) for s in langkah if s["command"] == "proto.interaction.add"]
    for s in langkah:
        if s["command"] == "node.create":
            telusur(s["params"])
            s["params"]["select"] = False
        elif s["command"] == "page.add":
            nomor[s.pop("_no")] = berikut
            berikut += 1
    for s in (s for s in langkah if s["command"] == "proto.interaction.add"):
        dari, tuju = acuan.pop(0)
        s["params"]["id"], s["params"]["action"]["dest"] = nomor[dari], nomor[tuju]


def cli(*argumen):
    r = subprocess.run([FIGCRAFT, *map(str, argumen)], capture_output=True, encoding="utf-8", timeout=280)
    if r.returncode:
        raise SystemExit((r.stdout + r.stderr)[-1500:])
    return r.stdout


def utama():
    SEMENTARA.mkdir(exist_ok=True)
    layar = json.loads((SEMENTARA / "layar.json").read_text(encoding="utf-8")) if "--lewati-ukur" in sys.argv else ukur()
    langkah.append({"command": "page.rename", "params": {"name": "Fondasi"}})
    fondasi()
    papan_alur(layar)
    prototipe(layar)
    nomori()
    hasil = DESAIN / "gandengin-ui.figcraft"
    skrip = SEMENTARA / "langkah.json"
    skrip.write_text(json.dumps(langkah), encoding="utf-8")
    keluar = cli("run", skrip, "--out", hasil)
    galat = [b for b in keluar.splitlines() if '"error"' in b or '"ok":false' in b]
    print("\n".join(galat[:5]) or f"{hasil.name}: {len(LAYAR)} layar, {len(semua)} lapisan")


if __name__ == "__main__":
    utama()
