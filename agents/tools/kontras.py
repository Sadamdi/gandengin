"""Memeriksa kontras warna aplikasi, terang dan gelap, dari app_colors.dart.

    python agents/tools/kontras.py                    semua pasangan yang dipakai
    python agents/tools/kontras.py "#FF7A3D" "#2A1206"

Batasnya WCAG AA: 4,5 untuk teks biasa, 3 untuk teks besar dan ikon.
"""

import re
import sys
from pathlib import Path

SUMBER = Path(__file__).resolve().parents[2] / "frontend/lib/core/theme/app_colors.dart"
# (depan, belakang, batas)
PASANGAN = [
    ("ink", "background", 4.5), ("ink", "surface", 4.5), ("muted", "background", 4.5), ("muted", "surface", 4.5),
    ("onPrimary", "primary", 4.5), ("primary", "background", 4.5), ("primary", "surface", 4.5), ("primary", "primarySoft", 4.5),
    ("onAction", "action", 4.5), ("onActionSoft", "actionSoft", 4.5), ("danger", "surface", 4.5), ("danger", "dangerSoft", 4.5),
    ("onBoard", "board", 4.5), ("onBoardMuted", "board", 4.5), ("onBoard", "boardInner", 4.5), ("action", "board", 3),
]  # fmt: skip


def terang(kode: str) -> float:
    saluran = [int(kode.lstrip("#")[i : i + 2], 16) / 255 for i in (0, 2, 4)]
    r, g, b = (c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in saluran)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def rasio(a: str, b: str) -> float:
    tinggi, rendah = sorted((terang(a), terang(b)), reverse=True)
    return (tinggi + 0.05) / (rendah + 0.05)


def main() -> None:
    if len(sys.argv) == 3:
        print(f"{rasio(*sys.argv[1:]):.2f} : 1")
        return
    isi = SUMBER.read_text(encoding="utf8")
    kurang = 0
    for tema in ("light", "dark"):
        blok = re.search(rf"static const {tema} = AppColors\((.*?)\);", isi, re.S).group(1)
        warna = dict(re.findall(r"(\w+): Color\(0xFF(\w{6})\)", blok))
        for depan, belakang, batas in PASANGAN:
            nilai = rasio(warna[depan], warna[belakang])
            kurang += nilai < batas
            print(f"{'ok    ' if nilai >= batas else 'KURANG'} {tema:5} {depan:13} di {belakang:12} {nilai:5.2f} (batas {batas})")
    raise SystemExit(1 if kurang else 0)


if __name__ == "__main__":
    main()
