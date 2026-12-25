"""Logo dan maskot Gandengin sebagai SVG. Semua dihitung dari angka di berkas ini.

Logo: huruf "g" dari cincin (agent) dan kait (kamu) yang saling mengunci.
Kait lewat di depan cincin di atas, lalu di belakang cincin di bawah.
"""

from math import acos, cos, pi, sin

HIJAU = "#0B6B4B"
JINGGA = "#FF7A3D"
KRIM = "#FFF6E9"
TINTA = "#10241C"

CX, CY, R, TEBAL = 46, 37, 23, 11
KAIT_X, KAIT_ATAS, KAIT_BAWAH, KAIT_R = 55, 8.5, 67, 14.5
CELAH = 2.6


def _busur(cx, cy, r, a, b):
    besar = 1 if abs(b - a) > pi else 0
    return (
        f"M{cx + r * cos(a):.2f} {cy + r * sin(a):.2f}"
        f"A{r} {r} 0 {besar} 1 {cx + r * cos(b):.2f} {cy + r * sin(b):.2f}"
    )


def logo(cincin=HIJAU, kait=JINGGA, latar="#FFFFFF"):
    """Isi SVG 96 x 96. `latar` mengisi celah di persilangan, jadi harus sama dengan warna di belakangnya."""
    silang = acos((KAIT_X - CX) / R)
    mulai, akhir = silang - 0.95, silang + 0.6
    tebal_celah = TEBAL + 2 * CELAH
    return (
        f'<circle cx="{CX}" cy="{CY}" r="{R}" fill="none" stroke="{cincin}" stroke-width="{TEBAL}"/>'
        f'<path d="M{KAIT_X} {KAIT_ATAS}V{CY}" fill="none" stroke="{latar}" stroke-width="{tebal_celah}" stroke-linecap="butt"/>'
        f'<path d="M{KAIT_X} {KAIT_ATAS}V{KAIT_BAWAH}a{KAIT_R} {KAIT_R} 0 0 1 -{2 * KAIT_R} 0" fill="none" stroke="{kait}" stroke-width="{TEBAL}" stroke-linecap="round"/>'
        f'<path d="{_busur(CX, CY, R, mulai, akhir)}" fill="none" stroke="{latar}" stroke-width="{tebal_celah}"/>'
        f'<path d="{_busur(CX, CY, R, mulai - 0.06, akhir + 0.06)}" fill="none" stroke="{cincin}" stroke-width="{TEBAL}"/>'
    )


# Maskot "Kait": cincin yang sama menjadi badan, kait menjadi tangan.
# Suasana hati menunjukkan keadaan agent, bukan hiasan.
MATA = {
    "siap": '<ellipse cx="82" cy="98" rx="6" ry="8.500" fill="{t}"/><ellipse cx="112" cy="98" rx="6" ry="8.500" fill="{t}"/><circle cx="84" cy="95" r="2" fill="#FFFFFF"/><circle cx="114" cy="95" r="2" fill="#FFFFFF"/>',
    "kerja": '<ellipse cx="86" cy="103" rx="6" ry="6.500" fill="{t}"/><ellipse cx="116" cy="103" rx="6" ry="6.500" fill="{t}"/><circle cx="88" cy="104" r="1.800" fill="#FFFFFF"/><circle cx="118" cy="104" r="1.800" fill="#FFFFFF"/>',
    "tunggu": '<ellipse cx="82" cy="95" rx="6.500" ry="9" fill="{t}"/><ellipse cx="112" cy="95" rx="6.500" ry="9" fill="{t}"/><circle cx="84" cy="91" r="2.200" fill="#FFFFFF"/><circle cx="114" cy="91" r="2.200" fill="#FFFFFF"/>',
    "selesai": '<path d="M75 100q7 -10 14 0M105 100q7 -10 14 0" fill="none" stroke="{t}" stroke-width="4.500" stroke-linecap="round"/>',
    "bingung": '<circle cx="82" cy="99" r="6" fill="{t}"/><circle cx="112" cy="99" r="4" fill="{t}"/><path d="M104 86l14 -4" fill="none" stroke="{t}" stroke-width="4" stroke-linecap="round"/>',
}
MULUT = {
    "siap": '<path d="M90 113q7 6 14 0" fill="none" stroke="{t}" stroke-width="4" stroke-linecap="round"/>',
    "kerja": '<path d="M95 118h10" fill="none" stroke="{t}" stroke-width="4" stroke-linecap="round"/>',
    "tunggu": '<ellipse cx="97" cy="115" rx="5" ry="4" fill="{t}"/>',
    "selesai": '<path d="M87 110h20a10 10 0 0 1 -20 0Z" fill="{t}"/>',
    "bingung": '<path d="M89 117q4 -5 8 0t8 0" fill="none" stroke="{t}" stroke-width="4" stroke-linecap="round"/>',
}
# Tangan kanan (kait besar) dan tangan kiri per suasana.
TANGAN = {
    "siap": ("M152 118V140a13 13 0 0 1 -26 0", "M44 118q-16 8 -14 26"),
    "kerja": ("M152 112q12 10 2 26a13 13 0 0 1 -22 -10", "M44 118q-12 14 0 28"),
    "tunggu": ("M150 86V44a13 13 0 0 1 26 0", "M44 118q-16 8 -14 26"),
    "selesai": ("M150 86V48a13 13 0 0 1 26 0", "M46 86V48a13 13 0 0 0 -26 0"),
    "bingung": ("M152 104q20 -4 18 -22a11 11 0 0 0 -20 -6", "M44 118q-16 8 -14 26"),
}


def maskot(suasana="siap", badan=HIJAU, tangan=JINGGA, muka=KRIM, tinta=TINTA):
    """Isi SVG 200 x 200."""
    kanan, kiri = TANGAN[suasana]
    return (
        f'<path d="{kiri}" fill="none" stroke="{badan}" stroke-width="15" stroke-linecap="round"/>'
        f'<path d="M80 150v24M114 150v24" fill="none" stroke="{badan}" stroke-width="15" stroke-linecap="round"/>'
        f'<circle cx="97" cy="104" r="50" fill="{muka}" stroke="{badan}" stroke-width="18"/>'
        f'<path d="{kanan}" fill="none" stroke="{tangan}" stroke-width="16" stroke-linecap="round"/>'
        + MATA[suasana].format(t=tinta)
        + MULUT[suasana].format(t=tinta)
    )


def svg(isi, ukuran, kotak, tinggi=None):
    t = tinggi or ukuran
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{ukuran}" height="{t}" viewBox="0 0 {kotak} {kotak}">{isi}</svg>'
