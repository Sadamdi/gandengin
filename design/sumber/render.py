"""Menyimpan gambar tiap papan ke design/render/, supaya desain bisa dilihat tanpa FigCraft."""

import subprocess

from bangun import DESAIN, FIGCRAFT

berkas, tujuan = DESAIN / "gandengin-ui.figcraft", DESAIN / "render"
tujuan.mkdir(exist_ok=True)
proses = [
    subprocess.Popen([FIGCRAFT, "export", str(berkas), "--page", halaman, "--scale", skala, "--out", str(tujuan)])
    for halaman, skala in (("Fondasi", "1"), ("Layar per alur", "0.75"))
]
raise SystemExit(max(p.wait(timeout=120) for p in proses))
