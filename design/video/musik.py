"""Musik dan bunyi film, dibuat dari gelombang sinus dan derau. 120 ketuk per menit.

Tidak memakai rekaman orang lain, jadi tidak ada lisensi yang perlu dicatat.
"""

import wave
from pathlib import Path

import numpy as np

SR = 44100
KETUK = 0.5


def amplop(n: int, naik: float, redup: float) -> np.ndarray:
    t = np.arange(n) / SR
    return np.minimum(t / naik, 1) * np.exp(-t / redup)


def nada(f: float, lama: float, redup: float, warna=(1.0,), naik=0.004) -> np.ndarray:
    t = np.arange(int(lama * SR)) / SR
    return sum(a * np.sin(2 * np.pi * f * (i + 1) * t) for i, a in enumerate(warna)) * amplop(len(t), naik, redup)


def hz(midi: float) -> float:
    return 440 * 2 ** ((midi - 69) / 12)


def derau(lama: float, redup: float, halus: int, benih: int) -> np.ndarray:
    n = int(lama * SR)
    r = np.random.default_rng(benih).standard_normal(n)
    return (r - np.convolve(r, np.ones(halus) / halus, "same")) * amplop(n, 0.002, redup)


def sapuan(lama: float = 0.55) -> np.ndarray:
    n = int(lama * SR)
    r = np.convolve(np.random.default_rng(5).standard_normal(n), np.ones(24) / 24, "same")
    return r * np.sin(np.linspace(0, np.pi, n)) ** 2


def buat(tujuan: Path, lama: float, kunci: list[float], pindah: list[float], letup: list[float]) -> None:
    kiri, kanan = np.zeros(int((lama + 1) * SR)), np.zeros(int((lama + 1) * SR))

    def taruh(x, t, vol=1.0, arah=0.0):
        i = int(t * SR)
        x = x[: len(kiri) - i]
        kiri[i : i + len(x)] += x * vol * (1 - arah) ** 0.5
        kanan[i : i + len(x)] += x * vol * (1 + arah) ** 0.5

    tendang_t = np.arange(int(0.3 * SR)) / SR
    tendang = np.sin(2 * np.pi * np.cumsum(48 + 80 * np.exp(-tendang_t * 28)) / SR) * amplop(len(tendang_t), 0.002, 0.1)
    kayu = (1, 0, 0.0, 0.28, 0, 0, 0, 0, 0.06)
    # F, C, Dm, Bb. Pembuka hanya nada petik, iramanya masuk saat logo mengunci.
    akor = [(53, 57, 60, 64), (48, 55, 60, 64), (50, 57, 62, 65), (46, 53, 58, 62)]
    pola = [0, 2, 3, 1, 2, 3, 1, 2]
    for b in range(int(lama / KETUK)):
        t = b * KETUK
        a = akor[(b // 4) % 4]
        penuh = 2.5 <= t < lama - 2
        # Musik menahan napas sebelum kait digeser mengunci.
        tahan = kunci[1] - 1.1 < t < kunci[1] - 0.05
        for s in range(2):
            i = (b * 2 + s) % 8
            taruh(nada(hz(a[pola[i]] + 12), 0.7, 0.2, kayu), t + s * KETUK / 2, 0.05 if tahan else 0.13, 0.35 if i % 2 else -0.35)
        if not penuh or tahan:
            continue
        taruh(tendang, t, 0.5 if b % 2 == 0 else 0.0)
        if b % 2:
            taruh(derau(0.16, 0.045, 5, 2), t, 0.1)
        taruh(derau(0.05, 0.014, 3, 3), t + KETUK / 2, 0.06, 0.2)
        if b % 4 in (0, 3):
            taruh(nada(hz(a[0] - 12), 0.8, 0.3, (1, 0.3, 0.1), 0.01), t, 0.26)
        if b % 4 == 0:
            for j, m in enumerate(a):
                taruh(nada(hz(m), 2.2, 1.1, (1, 0.2), 0.25), t, 0.045, (j - 1.5) / 4)

    def terkunci(t, vol=1.0):
        taruh(derau(0.04, 0.008, 3, 9), t, 0.5 * vol)
        for j, m in enumerate((77, 81, 84)):
            taruh(nada(hz(m), 1.4, 0.45, kayu), t + 0.05 * j, 0.2 * vol, (j - 1) / 3)

    for i, t in enumerate(kunci):
        terkunci(t, 1.3 if i == 1 else 1)
    for t in pindah:
        taruh(sapuan(), t - 0.28, 0.55)
    for t in letup:
        taruh(nada(hz(79), 0.18, 0.04, (1, 0.3)), t, 0.16)

    akhir = int(lama * SR)
    suara = np.stack([kiri[:akhir], kanan[:akhir]], 1)
    suara[-int(0.9 * SR) :] *= np.linspace(1, 0, int(0.9 * SR))[:, None]
    suara = np.tanh(suara * 1.25)
    suara *= 0.84 / np.abs(suara).max()
    with wave.open(str(tujuan), "wb") as w:
        w.setparams((2, 2, SR, 0, "NONE", ""))
        w.writeframes((suara * 32767).astype("<i2").tobytes())
