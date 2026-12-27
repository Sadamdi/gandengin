"""Menaruh rekaman demo ke bingkai 1920 x 1080 bersama teks penjelasnya.

    python design/video/demo/rangkai.py --cuplikan 3 40 120   beberapa detik dulu, sebagai PNG
    python design/video/demo/rangkai.py                       seluruhnya, menjadi demo.mp4

Membaca frontend/build/demo: mentah.mkv, acara.json, dan waktu.json (hasil ambil.py).
Isi waktu.json: "jam_rekaman" (jam mulai rekaman) dan detik tiap langkah di rekamannya, dengan "mulai"
dan "akhir" sebagai batas yang dipakai. Betulkan detiknya dari gambar:
    python agents/tools/lembar.py frontend/build/demo/mentah.mkv --tiap 1

Rekamannya tidak dipotong dan kecepatannya tidak diubah. Hanya ujungnya yang dirapikan.
Butuh ffmpeg, Chrome, dan `pip install playwright opencv-python pillow numpy`.
"""

import json
import subprocess
import sys
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

SINI = Path(__file__).resolve().parent
AKAR = SINI.parents[2]
KERJA = AKAR / "frontend" / "build" / "demo"
sys.path[:0] = [str(SINI), str(SINI.parent)]
import musik  # noqa: E402
import panel  # noqa: E402

LAJU, PEKERJA = 30, 4
LEBAR, TINGGI = 1920, 1080
W0, H0 = 756, 1600  # ukuran rekaman scrcpy
SKALA_SENTUH = W0 / 1080
TEBAL = 20  # tebal badan HP, dalam piksel rekaman
KANAN = 1808  # sisi kanan HP di layar

waktu = json.loads((KERJA / "waktu.json").read_text())
MULAI, LAMA = waktu["mulai"], waktu["akhir"] - waktu["mulai"]
TOTAL = round(LAMA * LAJU)


def detik(langkah: str, geser: float) -> float:
    return max(0.0, waktu[langkah] + geser - MULAI)


awal_panel = [detik(p[0], p[1]) for p in panel.PANEL]
kamera_kunci = [(detik(n, g), besar, pusat) for n, g, besar, pusat in panel.KAMERA]
sentuhan = [(s[0] - waktu["jam_rekaman"] - MULAI, *s[1:]) for s in json.loads((KERJA / "acara.json").read_text())["sentuh"]]


def buat_panel() -> list[np.ndarray]:
    from playwright.sync_api import sync_playwright

    hasil = []
    with sync_playwright() as p:
        peramban = p.chromium.launch(channel="chrome")
        tab = peramban.new_page(viewport={"width": LEBAR, "height": TINGGI})
        for i, (_, _, tahap, judul, isi, daftar) in enumerate(panel.PANEL):
            berkas = KERJA / "panel.html"
            berkas.write_text(panel.halaman(AKAR, tahap, judul, isi, daftar), encoding="utf8")
            tab.goto(berkas.as_uri())
            tab.evaluate("document.fonts.ready.then(() => 1)")
            atas, bawah = tab.evaluate(
                "(() => { const r = [...document.querySelectorAll('main>*')].map(e => e.getBoundingClientRect()); return [r[0].top, r.at(-1).bottom] })()"
            )
            if atas <= 150 or bawah >= 960:
                raise SystemExit(f"Teks terlalu panjang: {judul}")
            tab.screenshot(path=str(KERJA / f"panel-{i}.png"))
        peramban.close()
    for i in range(len(panel.PANEL)):
        hasil.append(cv2.imread(str(KERJA / f"panel-{i}.png")))
    return hasil


def sudut_bulat(w: int, h: int, r: int) -> np.ndarray:
    m = np.zeros((h, w), np.uint8)
    cv2.rectangle(m, (r, 0), (w - r, h), 255, -1)
    cv2.rectangle(m, (0, r), (w, h - r), 255, -1)
    for x, y in ((r, r), (w - r - 1, r), (r, h - r - 1), (w - r - 1, h - r - 1)):
        cv2.circle(m, (x, y), r, 255, -1, cv2.LINE_AA)
    return m


PW, PH = W0 + 2 * TEBAL, H0 + 2 * TEBAL
LUAR = sudut_bulat(PW, PH, 98)
DALAM = sudut_bulat(W0, H0, 78)[:, :, None] / 255


def kamera(t: float) -> tuple[float, float]:
    i = max(k for k, kunci in enumerate(kamera_kunci) if t >= kunci[0])
    a, b = kamera_kunci[max(i - 1, 0)], kamera_kunci[i]
    u = min((t - b[0]) / 0.8, 1) if i else 1
    u = u * u * (3 - 2 * u)
    return a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u


def gambar_sentuhan(img: np.ndarray, t: float) -> np.ndarray:
    for mulai, jenis, *titik in sentuhan:
        u = t - mulai - 0.35  # jeda perintah adb sampai ke layar
        if jenis == "tap" and 0 <= u < 0.5:
            x, y, kuat, jari = *titik, 1 - u / 0.5, 30 + 34 * u
        elif jenis == "usap" and 0 <= u < titik[4] / 1000 + 0.15:
            f = min(u / (titik[4] / 1000), 1)
            x, y, kuat, jari = titik[0] + (titik[2] - titik[0]) * f, titik[1] + (titik[3] - titik[1]) * f, 0.9, 36
        else:
            continue
        lapis = img.copy()
        cv2.circle(lapis, (int(x * SKALA_SENTUH), int(y * SKALA_SENTUH)), int(jari), (61, 122, 255), -1, cv2.LINE_AA)
        cv2.addWeighted(lapis, 0.55 * kuat, img, 1 - 0.55 * kuat, 0, img)
    return img


HURUF = ImageFont.truetype(str(AKAR / "frontend/assets/fonts/Figtree-600.ttf"), 25)
_jam: dict[int, np.ndarray] = {}


def penunjuk_waktu(t: int) -> np.ndarray:
    if t not in _jam:
        g = Image.new("RGB", (470, 72), (11, 75, 54))
        tulis = ImageDraw.Draw(g)
        tulis.text((470, 4), f"{t // 60}:{t % 60:02}  Satu rekaman, tanpa potongan", font=HURUF, fill=(207, 230, 218), anchor="ra")
        tulis.text((470, 38), f"APK rilis {panel.VERSI} di emulator, data contoh", font=HURUF, fill=(143, 187, 167), anchor="ra")
        _jam[t] = np.array(g)[:, :, ::-1]
    return _jam[t]


def panel_ke(t: float) -> int:
    return max(k for k, w in enumerate(awal_panel) if t >= w)


def bingkai(rekaman: np.ndarray, t: float, lembar: list[np.ndarray]) -> np.ndarray:
    i = panel_ke(t)
    u = (t - awal_panel[i]) / 0.4
    dasar = lembar[i].copy() if i == 0 or u >= 1 else cv2.addWeighted(lembar[i], u, lembar[i - 1], 1 - u, 0)
    dasar[62:134, 540:1010] = penunjuk_waktu(int(t))

    layar = gambar_sentuhan(rekaman.copy(), t)
    badan = np.full((PH, PW, 3), (23, 31, 10), np.uint8)
    isi = badan[TEBAL:-TEBAL, TEBAL:-TEBAL]
    badan[TEBAL:-TEBAL, TEBAL:-TEBAL] = (layar * DALAM + isi * (1 - DALAM)).astype(np.uint8)

    besar, pusat = kamera(t)
    k = 1048 / PH * besar
    lebar, tinggi = PW * k, PH * k
    x = KANAN + (besar - 1) * 50 - lebar
    y = min(16, max(1064 - tinggi, 540 - (TEBAL + H0 * pusat) * k)) if besar > 1.001 else 16
    if k < 0.8:  # dikecilkan dulu supaya hurufnya halus
        ukuran = (round(lebar), round(tinggi))
        badan, topeng = (cv2.resize(m, ukuran, interpolation=cv2.INTER_AREA) for m in (badan, LUAR))
        letak = np.array([[1, 0, x], [0, 1, y]], np.float32)
    else:
        topeng, letak = LUAR, np.array([[k, 0, x], [0, k, y]], np.float32)
    x0 = max(int(x) - 2, 0)
    letak[0, 2] -= x0
    kotak = (LEBAR - x0, TINGGI)
    depan = cv2.warpAffine(badan, letak, kotak, flags=cv2.INTER_LINEAR)
    tutup = cv2.warpAffine(topeng, letak, kotak, flags=cv2.INTER_LINEAR)[:, :, None].astype(np.float32) / 255
    dasar[:, x0:] = (depan * tutup + dasar[:, x0:] * (1 - tutup)).astype(np.uint8)
    return dasar


def baca(awal: int, akhir: int):
    saring = (
        f"fps={LAJU},scale={W0}:{H0},tpad=stop_mode=clone:stop_duration=20,trim=start={MULAI}:duration={LAMA},"
        f"setpts=PTS-STARTPTS,trim=start_frame={awal}:end_frame={akhir}"
    )
    proses = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-i", str(KERJA / "mentah.mkv"), "-vf", saring, "-f", "rawvideo", "-pix_fmt", "bgr24", "-"],
        stdout=subprocess.PIPE,
    )
    n, ukuran = awal, W0 * H0 * 3
    while len(b := proses.stdout.read(ukuran)) == ukuran:
        yield n, b
        n += 1


def cuplikan(pilihan: list[float]) -> None:
    lembar = buat_panel()
    for t in pilihan:
        n = round(t * LAJU)
        for _, b in baca(n, n + 1):
            tujuan = KERJA / f"cuplikan-{t:g}.png"
            cv2.imwrite(str(tujuan), bingkai(np.frombuffer(b, np.uint8).reshape(H0, W0, 3), t, lembar))
            print(tujuan)


def render_bagian(nomor: int) -> None:
    cv2.setNumThreads(2)
    lembar = [cv2.imread(str(KERJA / f"panel-{i}.png")) for i in range(len(panel.PANEL))]
    awal, akhir = TOTAL * nomor // PEKERJA, TOTAL * (nomor + 1) // PEKERJA
    keluar = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "bgr24", "-s", f"{LEBAR}x{TINGGI}", "-r", str(LAJU), "-i", "-",
         "-c:v", "libx264", "-threads", "3", "-preset", "fast", "-crf", "19", "-pix_fmt", "yuv420p", str(KERJA / f"bagian-{nomor}.mp4")],
        stdin=subprocess.PIPE,
    )  # fmt: skip
    b_lalu = kunci_lalu = hasil = None
    jumlah = 0
    for n, b in baca(awal, akhir):
        t = n / LAJU
        bergerak = t - awal_panel[panel_ke(t)] < 0.5 or any(0 <= t - s[0] < 1.8 for s in sentuhan)
        # Bingkai yang sama persis dengan sebelumnya tidak dihitung ulang.
        kunci = None if bergerak else (kamera(t), panel_ke(t), int(t))
        if kunci is None or kunci != kunci_lalu or b != b_lalu:
            hasil = bingkai(np.frombuffer(b, np.uint8).reshape(H0, W0, 3), t, lembar).tobytes()
        b_lalu, kunci_lalu = b, kunci
        keluar.stdin.write(hasil)
        jumlah += 1
    keluar.stdin.close()
    if keluar.wait() or jumlah != akhir - awal:
        raise SystemExit(f"Bagian {nomor} hanya {jumlah} dari {akhir - awal} bingkai")


def semua() -> None:
    buat_panel()
    anak = [subprocess.Popen([sys.executable, __file__, "--bagian", str(i)]) for i in range(PEKERJA)]
    suara = KERJA / "musik.wav"
    musik.buat(suara, LAMA, [detik("hasil", 0), detik("tercatat", 0)], awal_panel[1:], [])
    if any([p.wait() for p in anak]):
        raise SystemExit("Ada bagian yang gagal.")
    daftar = KERJA / "bagian.txt"
    daftar.write_text("".join(f"file 'bagian-{i}.mp4'\n" for i in range(PEKERJA)))
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-f", "concat", "-i", str(daftar), "-i", str(suara),
         "-af", f"volume=0.28,afade=t=in:d=1.5,afade=t=out:st={LAMA - 2.5}:d=2.5", "-c:v", "copy", "-c:a", "aac", "-b:a", "160k",
         "-movflags", "+faststart", "-shortest", str(KERJA / "demo.mp4")],
        check=True,
    )  # fmt: skip
    print(KERJA / "demo.mp4", TOTAL, "bingkai")


if __name__ == "__main__":
    if "--bagian" in sys.argv:
        render_bagian(int(sys.argv[2]))
    elif "--cuplikan" in sys.argv:
        cuplikan([float(x) for x in sys.argv[2:]])
    else:
        semua()
