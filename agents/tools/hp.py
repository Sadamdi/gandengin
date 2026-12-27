"""Mengendalikan aplikasi di emulator atau HP lewat adb.

    python agents/tools/hp.py pohon                     daftar teks dan letaknya di layar
    python agents/tools/hp.py ketuk "Mulai mencoba"     ketuk berdasarkan teks
    python agents/tools/hp.py ketuk "Komisi" tunggu "Catat komisi" lihat komisi.png

Beberapa perintah boleh ditulis berurutan:
    buka                      membuka aplikasi
    bersihkan                 menghapus data aplikasi, kembali seperti baru dipasang
    ketuk <teks>              menunggu teksnya muncul, lalu mengetuk
    tunggu <teks>             menunggu teksnya muncul
    isi <teks>                mengetik di isian yang sedang aktif
    tik <x> <y>               mengetuk titik
    geser <x1> <y1> <x2> <y2> <ms>
    tombol <kode>             4 kembali, 66 enter, 123 ke ujung teks
    diam <detik>
    lihat <berkas.png>        menyimpan gambar layar

Env: ANDROID_SERIAL memilih perangkat, ADB menunjuk adb kalau tidak ada di PATH.
"""

import os
import re
import shutil
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

PAKET = "id.pecuteyay.gandengin"
# (waktu, jenis, koordinat ...), dipakai perekam video demo untuk menggambar titik sentuh.
catatan: list[tuple] = []


def letak_adb() -> str:
    sdk = os.environ.get("ANDROID_HOME") or os.environ.get("ANDROID_SDK_ROOT") or ""
    calon = [os.environ.get("ADB"), shutil.which("adb"), Path(sdk, "platform-tools", "adb.exe"), Path(sdk, "platform-tools", "adb")]
    for c in calon:
        if c and Path(c).is_file():
            return str(c)
    raise SystemExit("adb tidak ditemukan. Isi env ADB atau ANDROID_HOME.")


def adb_mentah(*perintah: str, batas: int = 60) -> bytes:
    return subprocess.run([letak_adb(), *perintah], capture_output=True, timeout=batas).stdout


def adb(*perintah: str, batas: int = 60) -> str:
    return adb_mentah(*perintah, batas=batas).decode("utf8", "ignore")


def layar() -> list[tuple[str, tuple[int, ...], str]]:
    """(teks, kotak, jenis) untuk semua yang punya teks, ditambah isian kosong."""
    adb("shell", "uiautomator dump /data/local/tmp/layar.xml")
    isi = adb("shell", "cat /data/local/tmp/layar.xml")
    if "<?xml" not in isi:
        return []
    hasil = []
    for simpul in ET.fromstring(isi[isi.index("<?xml") :]).iter("node"):
        jenis = simpul.get("class", "").split(".")[-1]
        teks = simpul.get("content-desc") or simpul.get("text") or simpul.get("hint") or ""
        kotak = tuple(int(n) for n in re.findall(r"-?\d+", simpul.get("bounds", "")))
        if teks or jenis == "EditText":
            hasil.append((teks, kotak, jenis))
    return hasil


def cari(teks: str, detik: float = 40) -> tuple[int, ...]:
    """Yang teksnya sama persis didahulukan, lalu yang kotaknya paling kecil."""
    batas = time.time() + detik
    while time.time() < batas:
        cocok = [
            (t.lower() != teks.lower(), (k[2] - k[0]) * (k[3] - k[1]), k)
            for t, k, _ in layar()
            if teks.lower() in t.lower()
        ]
        if cocok:
            return min(cocok)[2]
        time.sleep(0.2)
    raise SystemExit(f"Tidak muncul: {teks}\nYang ada: {[t[:40] for t, _, _ in layar()]}")


def tik(x: int, y: int) -> None:
    catatan.append((time.time(), "tap", x, y))
    adb("shell", f"input tap {x} {y}")


def ketuk(teks: str, detik: float = 40) -> None:
    kiri, atas, kanan, bawah = cari(teks, detik)
    tik((kiri + kanan) // 2, (atas + bawah) // 2)


def geser(x1: int, y1: int, x2: int, y2: int, ms: int) -> None:
    catatan.append((time.time(), "usap", x1, y1, x2, y2, ms))
    adb("shell", f"input swipe {x1} {y1} {x2} {y2} {ms}")


def isi(teks: str) -> None:
    aman = teks.replace("'", "").replace(" ", "%s")
    adb("shell", f"input text '{aman}'")


def buka() -> None:
    # Tanpa -W: di Android 14 perintahnya bisa menunggu selamanya setelah pm clear.
    adb("shell", f"am start -n {PAKET}/.MainActivity")


def bersihkan() -> None:
    adb("shell", f"pm clear {PAKET}")


def lihat(berkas: str) -> None:
    Path(berkas).write_bytes(adb_mentah("exec-out", "screencap", "-p"))


def pohon() -> None:
    for teks, kotak, jenis in layar():
        print(kotak, jenis, teks[:110].replace("\n", " / "))


PERINTAH = {
    "buka": (buka, ()),
    "bersihkan": (bersihkan, ()),
    "ketuk": (ketuk, (str,)),
    "tunggu": (cari, (str,)),
    "isi": (isi, (str,)),
    "tik": (tik, (int, int)),
    "geser": (geser, (int,) * 5),
    "tombol": (lambda kode: adb("shell", f"input keyevent {kode}"), (int,)),
    "diam": (time.sleep, (float,)),
    "lihat": (lihat, (str,)),
    "pohon": (pohon, ()),
}


def main() -> None:
    sisa = sys.argv[1:]
    if not sisa or sisa[0] in ("-h", "--help"):
        raise SystemExit(__doc__)
    while sisa:
        nama = sisa.pop(0)
        if nama not in PERINTAH:
            raise SystemExit(f"Perintah tidak dikenal: {nama}\n{__doc__}")
        jalan, jenis = PERINTAH[nama]
        if len(sisa) < len(jenis):
            raise SystemExit(f"{nama} butuh {len(jenis)} isian")
        jalan(*[ubah(sisa.pop(0)) for ubah in jenis])


if __name__ == "__main__":
    main()
