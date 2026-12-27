"""Pratinjau maskot Kait: lima suasana di tiga latar dan tiga ukuran, dalam satu gambar.

    python agents/tools/maskot.py [maskot.png]

Sumbernya design/sumber/gambar.py. Jalankan setelah mengubah wajah, tangan, atau warna,
lalu lihat gambarnya. Ukuran kecil penting: di aplikasi maskot sering hanya 40 titik.
"""

import io
import sys
from pathlib import Path

import resvg_py
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "design" / "sumber"))
import gambar  # noqa: E402

# nama: (latar, badan, tangan), sama dengan pemakaiannya di aplikasi.
LATAR = {
    "terang": ("#F3F6F1", "#0B6B4B", "#FF7A3D"),
    "gelap": ("#0D1512", "#5CC79A", "#FF8E58"),
    "papan": ("#0B4B36", "#5CC79A", "#FF7A3D"),
}
UKURAN = (200, 72, 40)


def main() -> None:
    tujuan = Path(sys.argv[1] if len(sys.argv) > 1 else "maskot.png")
    lebar_sel, tinggi_sel = UKURAN[0] + 20, sum(UKURAN) + 60
    lembar = Image.new("RGB", (lebar_sel * len(gambar.MATA), tinggi_sel * len(LATAR)))
    tulis = ImageDraw.Draw(lembar)
    for b, (nama, (latar, badan, tangan)) in enumerate(LATAR.items()):
        atas = b * tinggi_sel
        tulis.rectangle((0, atas, lembar.width, atas + tinggi_sel), fill=latar)
        for k, suasana in enumerate(gambar.MATA):
            tulis.text((k * lebar_sel + 10, atas + 6), f"{suasana} / {nama}", fill="#888888")
            y = atas + 24
            for ukuran in UKURAN:
                svg = gambar.svg(gambar.maskot(suasana, badan, tangan), ukuran, 200)
                png = Image.open(io.BytesIO(bytes(resvg_py.svg_to_bytes(svg_string=svg))))
                lembar.paste(png, (k * lebar_sel + (lebar_sel - ukuran) // 2, y), png)
                y += ukuran + 8
    lembar.save(tujuan)
    print(tujuan)


if __name__ == "__main__":
    main()
