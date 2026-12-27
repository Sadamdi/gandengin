"""Memeriksa alat yang terpasang di komputer ini.

    python agents/tools/periksa_alat.py

Yang bertanda * dibutuhkan untuk mengubah kode. Letak khusus bisa diisi lewat env
FLUTTER, ADB, BLENDER, SCRCPY, dan FIGCRAFT_CLI.
"""

import importlib.util
import os
import shutil
import subprocess
from pathlib import Path

# nama: (perintah, env letaknya, argumen versi, wajib)
PROGRAM = {
    "Flutter": ("flutter", "FLUTTER", ["--version"], True),
    "Node.js": ("node", None, ["-v"], True),
    "pnpm": ("pnpm", None, ["-v"], True),
    "GitHub CLI": ("gh", None, ["--version"], True),
    "adb": ("adb", "ADB", ["--version"], False),
    "Blender": ("blender", "BLENDER", ["--version"], False),
    "FigCraft": ("figcraft-cli", "FIGCRAFT_CLI", ["--version"], False),
    "ffmpeg": ("ffmpeg", None, ["-version"], False),
    "scrcpy": ("scrcpy", "SCRCPY", ["--version"], False),
}
PUSTAKA = {
    "playwright": "mengukur layar dan merender film",
    "resvg_py": "SVG menjadi PNG",
    "segno": "QR poster",
    "PIL": "mengolah gambar (pip install pillow)",
    "numpy": "musik dan pemeriksaan bingkai",
    "cv2": "merangkai video demo (pip install opencv-python)",
}


def main() -> None:
    kurang = False
    for nama, (perintah, env, argumen, wajib) in PROGRAM.items():
        letak = (env and os.environ.get(env)) or shutil.which(perintah)
        ada = bool(letak and Path(letak).exists())
        versi = ""
        if ada:
            try:
                hasil = subprocess.run([letak, *argumen], capture_output=True, text=True, timeout=60, encoding="utf8", errors="ignore")
                baris = [b.strip() for b in (hasil.stdout + hasil.stderr).splitlines()]
                # Dilewati: bingkai pengumuman pembaruan Flutter, yang tidak memuat angka versi.
                versi = next((b for b in baris if any(h.isdigit() for h in b) and b[0].isascii()), "")[:70]
            except (OSError, subprocess.TimeoutExpired):
                versi = "ada, tetapi tidak menjawab"
        kurang |= wajib and not ada
        print(f"{'ada  ' if ada else 'BELUM'} {nama}{' *' if wajib else ''}: {versi}")
    for modul, guna in PUSTAKA.items():
        print(f"{'ada  ' if importlib.util.find_spec(modul) else 'BELUM'} python {modul}: {guna}")
    raise SystemExit(1 if kurang else 0)


if __name__ == "__main__":
    main()
