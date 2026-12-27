"""Merekam video demo: satu alur dari Beranda sampai izin tercatat, tanpa potongan.

    python design/video/demo/ambil.py siap      memasang keadaan awal: data bersih, akun contoh
    python design/video/demo/ambil.py latihan   menjalankan alurnya tanpa merekam
    python design/video/demo/ambil.py rekam     sama, sambil merekam layar

Titik ketuk dibuat untuk emulator 1080 x 2280. Kalau letak tombol di aplikasi berubah, ukur
ulang dengan `python agents/tools/hp.py pohon`. Hasilnya di frontend/build/demo:
mentah.mkv, acara.json (jam tiap langkah dan sentuhan), dan draf waktu.json.

Yang ditunggu adalah warna di layar, bukan jeda tetap, karena lama agent berubah-ubah.
Kalau satu langkah gagal, ulangi seluruh rekaman. Env: ANDROID_SERIAL, ADB, SCRCPY.
"""

import json
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

import numpy as np

AKAR = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(AKAR / "agents" / "tools"))
import hp  # noqa: E402

HASIL = AKAR / "frontend" / "build" / "demo"
BATAS_REKAM = 190
# Warna yang menandai layar tertentu, dibaca dari tangkapan layar tema terang.
UTAMA, LATAR, BAHAYA, PANGGUNG, JINGGA = (13, 110, 78), (243, 246, 241), (252, 228, 226), (221, 238, 226), (255, 122, 61)

acara: list[tuple[float, str]] = []
mulai = time.time()


def tanda(nama: str) -> None:
    acara.append((time.time(), nama))
    print(f"{time.time() - mulai:6.1f} {nama}", flush=True)


def piksel() -> np.ndarray:
    b = hp.adb_mentah("exec-out", "screencap")
    lebar, tinggi = map(int, np.frombuffer(b[:8], "<u4"))
    return np.frombuffer(b[-lebar * tinggi * 4 :], np.uint8).reshape(tinggi, lebar, 4)[:, :, :3].astype(int)


def tunggu(nama: str, *titik: tuple, bukan: tuple = (), detik: float = 60) -> None:
    """Tiap titik berisi (x, y, warna) atau (x, y, warna, toleransi). Pakai lebih dari satu
    titik: hijau muda dan merah muda di aplikasi hanya terpaut sedikit."""

    def cocok(p, x, y, warna, beda=30):
        return abs(p[y, x] - np.array(warna)).sum() < beda

    batas = time.time() + detik
    while time.time() < batas:
        p = piksel()
        if all(cocok(p, *t) for t in titik) and not any(cocok(p, *t) for t in bukan):
            return
    hp.lihat(str(HASIL / "gagal.png"))
    raise SystemExit(f"Layar {nama} tidak muncul. Lihat {HASIL / 'gagal.png'}")


def ketuk(x: int, y: int, jeda: float = 0) -> None:
    hp.tik(x, y)
    time.sleep(jeda)


def geser(*titik: int, jeda: float = 0) -> None:
    hp.geser(*titik)
    time.sleep(jeda)


def ketik(teks: str, per: int) -> None:
    """Dipotong supaya hurufnya muncul bertahap seperti orang mengetik."""
    potong = [teks[i : i + per].replace(" ", "%s") for i in range(0, len(teks), per)]
    hp.adb("shell", ";".join(f"input text '{p}'" for p in potong))


def siap() -> None:
    hp.bersihkan()
    time.sleep(3)
    hp.buka()
    hp.cari("Lewati", 60)
    time.sleep(2)
    hp.ketuk("Lewati")
    hp.ketuk("Coba tanpa daftar")
    time.sleep(1.5)
    kiri, atas, kanan, bawah = next(k for _, k, jenis in hp.layar() if jenis == "EditText")
    ketuk((kiri + kanan) // 2, (atas + bawah) // 2, 1)
    hp.isi("Rani")
    hp.ketuk("Mulai mencoba")
    hp.cari("Mau promosi apa hari ini?", 60)
    time.sleep(1)
    hp.lihat(str(HASIL / "beranda.png"))
    print("Siap. Periksa", HASIL / "beranda.png")


def alur() -> None:
    tanda("mulai")
    time.sleep(3.5)

    # 1. Tujuan dari pengguna, lalu agent bekerja
    ketuk(400, 1383, 0.7)
    tanda("ketik")
    ketik("alat masak untuk anak kos", 12)
    time.sleep(0.2)
    hp.adb("shell", "input keyevent 66")
    tanda("agent-cari")
    time.sleep(2)
    tunggu("hasil", (200, 760, PANGGUNG), (30, 1200, LATAR))
    tanda("hasil")
    time.sleep(5)
    geser(540, 1750, 540, 700, 500, jeda=0.7)
    ketuk(540, 2068, 0.5)
    geser(540, 1750, 540, 700, 450)
    tanda("langkah")
    time.sleep(4.5)
    geser(540, 500, 540, 2200, 160)
    geser(540, 500, 540, 2200, 160, jeda=0.3)

    # 2. Pengguna memilih, aturan brand terlihat
    ketuk(540, 1000, 1.3)
    geser(540, 1700, 540, 900, 450)
    tanda("aturan")
    time.sleep(3.2)

    # 3. Naskah, lalu kalimat berisiko dari pengguna
    ketuk(540, 1950, 1.1)
    ketuk(540, 2098)
    tanda("agent-naskah")
    time.sleep(2.5)
    tunggu("naskah", (600, 2120, UTAMA), (540, 2030, LATAR), (40, 2120, LATAR), (300, 2075, LATAR, 60))
    tanda("naskah")
    kiri, atas, kanan, bawah = next(k for t, k, _ in hp.layar() if t == "Ubah adegan 2")
    time.sleep(0.8)
    ketuk((kiri + kanan) // 2, (atas + bawah) // 2, 1.2)
    ketuk(900, 1600, 0.4)
    hp.adb("shell", "input keyevent 123")
    tanda("tulis-klaim")
    ketik(" Gratis ongkir ke mana pun.", 14)
    time.sleep(0.4)
    ketuk(540, 2010)
    tunggu("naskah tersimpan", (540, 160, LATAR), (40, 700, LATAR), detik=20)
    time.sleep(0.4)
    ketuk(290, 2120)
    tanda("periksa")
    tunggu("temuan", (75, 480, BAHAYA, 40), detik=25)
    tanda("temuan")
    time.sleep(0.8)
    geser(540, 1500, 540, 1000, 500, jeda=5.5)

    # 4. Agent hanya menulis draf, pengguna yang memberi izin
    ketuk(77, 160, 1)
    ketuk(540, 2120, 1.1)
    ketuk(500, 1750, 0.5)
    tanda("tulis-profil")
    ketik("Resep murah untuk anak kos", 14)
    time.sleep(0.2)
    ketuk(540, 2010)
    tanda("agent-proposal")
    time.sleep(2.5)
    tunggu("proposal", (980, 2120, UTAMA), (400, 2120, UTAMA), bukan=((100, 2075, UTAMA, 60),))
    tanda("proposal")
    time.sleep(2.5)
    ketuk(500, 390, 0.5)
    ketik("brand@example.com", 17)
    time.sleep(0.4)
    ketuk(680, 2032)
    tunggu("izin", (160, 1880, JINGGA, 60), detik=25)
    tanda("izin")
    time.sleep(5.5)
    geser(145, 1927, 1015, 1927, 1300)
    tanda("geser")
    tunggu("izin tercatat", (120, 1950, UTAMA), (540, 300, LATAR), detik=25)
    tanda("tercatat")
    time.sleep(7)
    tanda("akhir")


def rekam() -> None:
    scrcpy = os.environ.get("SCRCPY") or shutil.which("scrcpy")
    if not scrcpy:
        raise SystemExit("scrcpy tidak ditemukan. Isi env SCRCPY.")
    perintah = [scrcpy, "--no-playback", "--no-audio", "--no-window", f"--record={HASIL / 'mentah.mkv'}",
                "--max-size=1600", "--video-bit-rate=12M", "--max-fps=30", f"--time-limit={BATAS_REKAM}"]  # fmt: skip
    if serial := os.environ.get("ANDROID_SERIAL"):
        perintah[1:1] = ["-s", serial]
    awal = time.time()
    with (HASIL / "scrcpy.log").open("w") as log:
        proses = subprocess.Popen(perintah, env={**os.environ, "ADB": hp.letak_adb()}, stdout=log, stderr=subprocess.STDOUT)
        try:
            time.sleep(5)
            alur()
            # Dibiarkan berhenti sendiri di batas waktunya, supaya berkasnya tertutup utuh.
            proses.wait(timeout=BATAS_REKAM)
        except BaseException:
            proses.terminate()
            raise
    (HASIL / "acara.json").write_text(json.dumps({"acara": acara, "sentuh": hp.catatan}, indent=1))
    # Rekaman mulai sekitar satu detik setelah scrcpy dijalankan. Betulkan dari gambarnya.
    waktu = {nama: round(t - awal - 1, 1) for t, nama in acara}
    (HASIL / "waktu.json").write_text(json.dumps({"jam_rekaman": awal + 1, **waktu}, indent=1))
    print("Rekaman selesai. Cocokkan waktu.json dengan gambarnya sebelum merangkai.")


if __name__ == "__main__":
    HASIL.mkdir(parents=True, exist_ok=True)
    pilihan = {"siap": siap, "latihan": alur, "rekam": rekam}
    if len(sys.argv) != 2 or sys.argv[1] not in pilihan:
        raise SystemExit(__doc__)
    pilihan[sys.argv[1]]()
