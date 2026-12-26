"""Mengecilkan hasil render menjadi aset aplikasi.

    python design/ilustrasi/pasang.py <folder hasil bangun.py>
"""

import sys
from pathlib import Path

from PIL import Image

TUJUAN = Path(__file__).parents[2] / 'frontend/assets/ilustrasi'
TUJUAN.mkdir(parents=True, exist_ok=True)
for berkas in sorted(Path(sys.argv[1]).glob('*.png')):
    gambar = Image.open(berkas)
    if berkas.stem == 'kios':
        gambar = gambar.crop(gambar.getbbox())
    gambar.save(TUJUAN / f'{berkas.stem}.webp', quality=86, method=6, alpha_quality=90)
