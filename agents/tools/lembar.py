"""Menyusun video atau folder bingkai menjadi lembar gambar yang bisa dilihat sekali buka.

    python agents/tools/lembar.py film.mp4 --tiap 2           satu gambar per 2 detik
    python agents/tools/lembar.py film.mp4 --dari 60 --sampai 75 --tiap 0.5
    python agents/tools/lembar.py frontend/build/rekam/cari --tiap 0.2 --laju 30
    python agents/tools/lembar.py frontend/build/layar/light  semua gambar di folder

Waktu ditulis di sudut tiap gambar. Bingkai yang hampir seluruhnya hitam disebutkan.
Hasilnya lembar-1.png, lembar-2.png, dan seterusnya di folder --ke.
"""

import argparse
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


def dari_video(berkas: Path, tiap: float, dari: float, sampai: float | None, lebar: int):
    batas = [] if sampai is None else ["-t", str(sampai - dari)]
    ukur = subprocess.run(
        ["ffprobe", "-v", "error", "-select_streams", "v", "-show_entries", "stream=width,height", "-of", "csv=p=0", str(berkas)],
        capture_output=True, text=True, check=True,
    )  # fmt: skip
    w, h = map(int, ukur.stdout.strip().split(",")[:2])
    tinggi = round(h * lebar / w / 2) * 2
    proses = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-ss", str(dari), *batas, "-i", str(berkas),
         "-vf", f"fps={1 / tiap}:round=up,scale={lebar}:{tinggi}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
        stdout=subprocess.PIPE,
    )  # fmt: skip
    nomor = 0
    while len(isi := proses.stdout.read(lebar * tinggi * 3)) == lebar * tinggi * 3:
        yield f"{dari + nomor * tiap:.1f} dtk", Image.frombytes("RGB", (lebar, tinggi), isi)
        nomor += 1


def dari_folder(folder: Path, tiap: float | None, laju: int, lebar: int):
    berkas = sorted(p for p in folder.iterdir() if p.suffix in (".png", ".jpg", ".webp"))
    langkah = max(1, round(tiap * laju)) if tiap else 1
    for i, p in list(enumerate(berkas))[::langkah]:
        gambar = Image.open(p).convert("RGB")
        yield (f"{p.stem}  {i / laju:.1f} dtk" if tiap else p.stem), gambar.resize((lebar, round(gambar.height * lebar / gambar.width)))


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("sumber", type=Path)
    p.add_argument("--tiap", type=float, help="detik antar gambar, bawaan 1 untuk video")
    p.add_argument("--dari", type=float, default=0)
    p.add_argument("--sampai", type=float)
    p.add_argument("--laju", type=int, default=30, help="bingkai per detik untuk folder")
    p.add_argument("--lebar", type=int, default=240)
    p.add_argument("--kolom", type=int, default=8)
    p.add_argument("--baris", type=int, default=4)
    p.add_argument("--ke", type=Path, default=Path("."))
    a = p.parse_args()

    if a.sumber.is_dir():
        semua = list(dari_folder(a.sumber, a.tiap, a.laju, a.lebar))
    else:
        semua = list(dari_video(a.sumber, a.tiap or 1, a.dari, a.sampai, a.lebar))
    if not semua:
        raise SystemExit("Tidak ada gambar.")

    hitam = [nama for nama, g in semua if (np.asarray(g.convert("L")) < 16).mean() > 0.9]
    if hitam:
        print("Hampir hitam:", ", ".join(hitam))

    a.ke.mkdir(parents=True, exist_ok=True)
    tinggi = max(g.height for _, g in semua) + 18
    per_lembar = a.kolom * a.baris
    for n, awal in enumerate(range(0, len(semua), per_lembar), 1):
        isi = semua[awal : awal + per_lembar]
        baris = -(-len(isi) // a.kolom)
        lembar = Image.new("RGB", (a.kolom * (a.lebar + 6), baris * (tinggi + 6)), "#777")
        tulis = ImageDraw.Draw(lembar)
        for i, (nama, g) in enumerate(isi):
            x, y = i % a.kolom * (a.lebar + 6), i // a.kolom * (tinggi + 6)
            lembar.paste(g, (x, y + 18))
            tulis.text((x + 4, y + 3), nama, fill="white")
        tujuan = a.ke / f"lembar-{n}.png"
        lembar.save(tujuan)
        print(tujuan, len(isi), "gambar")


if __name__ == "__main__":
    main()
