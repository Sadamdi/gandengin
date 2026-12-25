"""Menulis logo, maskot, dan ikon aplikasi untuk Android dan web dari gambar.py.

    pip install resvg-py
    python design/sumber/aset.py
"""

import pathlib
import re

import resvg_py

from gambar import CX, HIJAU, JINGGA, KRIM, MATA, logo, maskot

AKAR = pathlib.Path(__file__).resolve().parents[2]
ASET = AKAR / "design" / "aset"
RES = AKAR / "frontend" / "android" / "app" / "src" / "main" / "res"
WEB = AKAR / "frontend" / "web"
PAPAN = "#0B4B36"
# Titik tengah isi logo di kotak 96 x 96.
TENGAH = (CX, 45)


def svg(isi, kotak=96):
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {kotak} {kotak}">{isi}</svg>\n'


def png(isi, ukuran, tujuan, kotak=96):
    teks = svg(isi, kotak).replace("<svg ", f'<svg width="{ukuran}" height="{ukuran}" ', 1)
    tujuan.parent.mkdir(parents=True, exist_ok=True)
    tujuan.write_bytes(bytes(resvg_py.svg_to_bytes(svg_string=teks)))


def di_tengah(isi, skala, kotak=96):
    x, y = kotak / 2 - TENGAH[0] * skala, kotak / 2 - TENGAH[1] * skala
    return f'<g transform="translate({x:.3f} {y:.3f}) scale({skala})">{isi}</g>'


def ikon(sudut=22, skala=0.74):
    return f'<rect width="96" height="96" rx="{sudut}" fill="{HIJAU}"/>' + di_tengah(logo(KRIM, JINGGA, HIJAU), skala)


def vektor(isi, skala, satu_warna=None):
    """VectorDrawable 108 dp. Isi logo muat di lingkaran aman 66 dp."""
    x, y = 54 - TENGAH[0] * skala, 54 - TENGAH[1] * skala
    jalur = ""
    for jenis, atribut in re.findall(r"<(circle|path)\s([^>]*)/>", isi):
        a = dict(re.findall(r'([\w-]+)="([^"]*)"', atribut))
        if jenis == "circle":
            cx, cy, r = (float(a[k]) for k in ("cx", "cy", "r"))
            a["d"] = f"M{cx - r} {cy}a{r} {r} 0 1 0 {2 * r} 0a{r} {r} 0 1 0 {-2 * r} 0"
        jalur += f'\n        <path android:pathData="{a["d"]}" android:strokeColor="{satu_warna or a["stroke"]}" android:strokeWidth="{a["stroke-width"]}" android:strokeLineCap="{a.get("stroke-linecap", "butt")}" />'
    return (
        '<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="108" android:viewportHeight="108">\n'
        f'    <group android:translateX="{x:.3f}" android:translateY="{y:.3f}" android:scaleX="{skala}" android:scaleY="{skala}">{jalur}\n    </group>\n</vector>\n'
    )


def tulis(tujuan, isi):
    tujuan.parent.mkdir(parents=True, exist_ok=True)
    tujuan.write_text(isi, encoding="utf-8", newline="\n")


def utama():
    tulis(ASET / "logo.svg", svg(logo()))
    tulis(ASET / "logo-di-atas-hijau.svg", svg(logo(KRIM, JINGGA, PAPAN)))
    tulis(ASET / "ikon.svg", svg(ikon()))
    png(ikon(0), 512, ASET / "ikon-512.png")
    for suasana in MATA:
        tulis(ASET / f"kait-{suasana}.svg", svg(maskot(suasana), 200))

    for nama, ukuran in (("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)):
        png(ikon(), ukuran, RES / f"mipmap-{nama}" / "ic_launcher.png")
    tulis(RES / "drawable" / "ic_launcher_depan.xml", vektor(logo(KRIM, JINGGA, HIJAU), 0.66))
    tulis(RES / "drawable" / "ic_pembuka.xml", vektor(logo(KRIM, JINGGA, PAPAN), 0.62))
    # Ikon bertema Android 13 hanya satu warna, jadi celah persilangan dihilangkan.
    tanpa_celah = re.sub(r'<path [^>]*stroke="CELAH"[^>]*/>', "", logo(KRIM, JINGGA, "CELAH"))
    tulis(RES / "drawable" / "ic_launcher_satu_warna.xml", vektor(tanpa_celah, 0.66, "#FFFFFFFF"))
    tulis(
        RES / "mipmap-anydpi-v26" / "ic_launcher.xml",
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ikon_latar" />\n'
        '    <foreground android:drawable="@drawable/ic_launcher_depan" />\n'
        '    <monochrome android:drawable="@drawable/ic_launcher_satu_warna" />\n'
        "</adaptive-icon>\n",
    )
    tulis(RES / "values" / "colors.xml", f'<resources>\n    <color name="ikon_latar">{HIJAU}</color>\n    <color name="papan">{PAPAN}</color>\n</resources>\n')

    for ukuran in (192, 512):
        png(ikon(), ukuran, WEB / "icons" / f"Icon-{ukuran}.png")
        png(ikon(0, 0.6), ukuran, WEB / "icons" / f"Icon-maskable-{ukuran}.png")
    png(ikon(), 32, WEB / "favicon.png")


if __name__ == "__main__":
    utama()
