"""Merangkai film promo dan poster bergerak dari rekaman aplikasi.

Rekam dulu:  cd frontend && flutter test tool/rekam
Lalu:        python design/video/rangkai.py [tegak lebar poster] [--cuplikan detik ...]

Hasilnya di design/video/hasil/. `--cuplikan` hanya mengambil beberapa gambar.
"""

import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import segno
from playwright.sync_api import sync_playwright

SINI = Path(__file__).resolve().parent
AKAR = SINI.parents[1]
REKAMAN = AKAR / "frontend" / "build" / "rekam"
HASIL = SINI / "hasil"
sys.path[:0] = [str(AKAR / "design" / "sumber"), str(SINI)]

import gambar  # noqa: E402
import musik  # noqa: E402
import poster  # noqa: E402

LAJU = 30
PEKERJA = 3
FORMAT = {"tegak": (1080, 1920, 28.0), "lebar": (1920, 1080, 28.0), "poster": (1080, 1350, 6.5)}


def rekaman(nama: str, titik: list, gelap: list | None = None) -> dict:
    sentuh = json.loads((REKAMAN / nama / "sentuh.json").read_text())
    return {"nama": nama, "titik": titik, "gelap": gelap or [], "sentuh": sentuh["sentuh"]}


# [detik film, nomor bingkai rekaman]. Bagian yang menunggu dipercepat.
KUNCI, AKHIR = 15.4, 24.4
KLIP = json.loads((SINI / "potongan.json").read_text())


def data() -> dict:
    silang = gambar.logo(cincin=gambar.KRIM, latar="#0B4B36").split("/>")
    return {
        "rekaman": "../../frontend/build/rekam",
        "kunci": KUNCI,
        "akhir": AKHIR,
        "klip": [rekaman(**k) for k in KLIP],
        "poster": [[0, 118], [1.0, 118], [2.4, 174], [4.4, 244], [6.5, 244]],
        "posterLompat": 2.5,
        # Dua busur terakhir logo: cincin yang lewat di depan kait.
        "silang": "/>".join(silang[-3:]),
        "maskot": {s: gambar.svg(gambar.maskot(s, badan="#5CC79A"), "100%", 200) for s in ("bingung", "selesai")},
        "qr": segno.make(poster.UNDUH, error="m").svg_data_uri(dark=gambar.TINTA, light=None, border=0),
    }


def potret(tugas) -> None:
    alamat, ukuran, bingkai, folder = tugas
    with sync_playwright() as p:
        peramban = p.chromium.launch(channel="chrome", args=["--allow-file-access-from-files"])
        halaman = peramban.new_page(viewport={"width": ukuran[0], "height": ukuran[1]})
        halaman.on("pageerror", lambda e: print("GALAT", e))
        halaman.goto(alamat)
        halaman.evaluate("document.fonts.ready")
        for i in bingkai:
            halaman.evaluate("t => gambar(t)", i / LAJU)
            halaman.screenshot(path=str(folder / f"{i:04d}.jpg"), type="jpeg", quality=94)
        peramban.close()


def main() -> None:
    argumen = sys.argv[1:]
    cuplikan = []
    if "--cuplikan" in argumen:
        batas = argumen.index("--cuplikan")
        cuplikan = [round(float(x) * LAJU) for x in argumen[batas + 1 :]]
        argumen = argumen[:batas]
    HASIL.mkdir(exist_ok=True)
    (SINI / "data.js").write_text("const DATA = " + json.dumps(data()), encoding="utf8")
    for nama in argumen or FORMAT:
        lebar, tinggi, lama = FORMAT[nama]
        if nama == "poster":
            (SINI / "poster.html").write_text(poster.html_bergerak(), encoding="utf8")
        folder = AKAR / "frontend" / "build" / "film" / nama
        folder.mkdir(parents=True, exist_ok=True)
        halaman = (SINI / ("poster.html" if nama == "poster" else "film.html")).as_uri()
        semua = cuplikan or list(range(round(lama * LAJU)))
        bagian = [semua[i::PEKERJA] for i in range(PEKERJA)]
        with ThreadPoolExecutor(PEKERJA) as kolam:
            list(kolam.map(potret, [(halaman, (lebar, tinggi), b, folder) for b in bagian if b]))
        if cuplikan:
            continue
        perintah = ["ffmpeg", "-y", "-v", "error", "-framerate", str(LAJU), "-i", str(folder / "%04d.jpg")]
        if nama != "poster":
            suara = folder.parent / "musik.wav"
            musik.buat(
                suara,
                lama,
                kunci=[2.4 + 0.66, KUNCI, AKHIR + 0.2 + 0.66],
                pindah=[4.5, 11.5, 17.0, AKHIR],
                letup=[6.6, 7.2, 7.8, 8.3, 22.3, 22.8, 23.3],
            )
            perintah += ["-i", str(suara), "-c:a", "aac", "-b:a", "192k"]
        perintah += ["-c:v", "libx264", "-crf", "19", "-preset", "medium", "-pix_fmt", "yuv420p", "-movflags", "+faststart"]
        subprocess.run([*perintah, "-shortest", str(HASIL / f"gandengin-{nama}.mp4")], check=True)
        print(nama, "selesai")


if __name__ == "__main__":
    main()
