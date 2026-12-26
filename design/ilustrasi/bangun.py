"""Merender ilustrasi Gandengin.

    blender --background --python design/ilustrasi/bangun.py -- <folder> [nama ...]
"""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import alat  # noqa: E402
import benda as b  # noqa: E402
from alat import Tempat  # noqa: E402



def dapur():
    with Tempat(-.5, -.3, .0, putar=-24):
        b.wajan()
        b.telur(-.1, .2, .07)
    b.panci(-.55, 2.1, .78, .9)


def kulit():
    b.botol_pompa(-.55, .5)
    b.tube(.75, .55, -12)
    b.toples_krim(.35, -.75)


def olahraga():
    b.botol_minum(.95, 1.0)
    b.barbel(-.15, 0, 14)
    b.tali_lompat()


def makanan():
    b.bungkus(.75, .55, -8)
    b.stoples_sambal(-.6, .1)
    b.cabai(-.1, -1.0, 12)
    b.cabai(.55, -.75, -28)


def fesyen():
    b.tas(-.1, .6, 6)
    b.topi(1.25, -.6, 0, -38)


def elektronik():
    b.headphone(-.2, .55, 8)
    b.pengisi_daya(1.75, .3)


def rumah():
    b.lampu(-.65, .1)
    b.tanaman(1.1, .1, 1.15)


def bayi():
    b.botol_susu(-.75, .35)
    b.balok(.35, .3, 0, 12, 'kaleng')
    b.balok(1.12, .1, 0, -8, 'kunyit')
    b.balok(.72, .2, .72, 22, 'hijau')


def buku():
    b.buku(0, 8, 2.5, 1.8, .42, 'hijau')
    b.buku(.42, -7, 2.3, 1.7, .36, 'kunyit', .05)
    b.buku(.78, 14, 2.1, 1.5, .3, 'kaleng', -.05)
    b.pensil(.1, -.1, 1.17, 35)


def digital():
    b.laptop()


def umum():
    b.kardus(0, 0, 18)


def kios():
    b.kios()
    b.alat_rekam()


# nama: (penyusun, lebar, tinggi, pengaturan kamera)
KAMERA_KIOS = dict(putar=14, tunduk=12, isi=.97, tanah=False)
SEMUA = {
    **{f.__name__: (f, 560, 560, {}) for f in
       (dapur, kulit, olahraga, makanan, fesyen, elektronik, rumah, bayi, buku, digital, umum)},
    'kios': (kios, 1280, 1080, KAMERA_KIOS),
    'studio': (b.studio, 900, 760, dict(putar=20, tunduk=16)),
    'surat': (b.surat, 760, 760, dict(putar=34, tunduk=14)),
    'komisi': (b.komisi, 900, 700, dict(putar=16, tunduk=20)),
    'putus': (b.putus, 900, 460, dict(putar=8, tunduk=38, isi=.9)),
    'rak': (b.rak, 760, 760, dict(putar=24, tunduk=14)),
    'caption': (b.caption, 760, 760, dict(putar=20, tunduk=10)),
}

if __name__ == '__main__':
    folder, *pilihan = sys.argv[sys.argv.index('--') + 1:]
    for nama in pilihan or SEMUA:
        susun, lebar, tinggi, kamera = SEMUA[nama]
        alat.mulai()
        susun()
        alat.foto(str(Path(folder) / f'{nama}.png'), lebar, tinggi, **kamera)
        print('jadi', nama, flush=True)
