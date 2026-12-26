"""Benda-benda di ilustrasi Gandengin. Satuan bebas, alas di z = 0."""

import math

import bmesh
from mathutils import Vector

from alat import Tempat, bola, bulat, donat, kotak, lempeng, lengkung, pasang, pipa, putaran, tabung, tulisan


def wajan():
    putaran(0, 0, .0, [(0, 0), (.75, .02), (1.1, .18), (1.32, .46), (1.38, .46), (1.34, .44)], 'besi', tutup=False)
    putaran(0, 0, .03, [(0, 0), (.74, .02), (1.08, .17), (1.33, .44)], 'tinta', tutup=False)
    pipa(lengkung((1.3, 0, .42), (1.7, 0, .5), (2.1, 0, .62), (2.75, 0, .7)), .115, 'kayu')
    pipa([(1.25, 0, .41), (1.62, 0, .47)], .075, 'besi')


def telur(x=0, y=0, z=0):
    with Tempat(x, y, z):
        n = 40
        tepi = [(.52 + .07 * math.sin(3 * a) + .05 * math.cos(5 * a + 1), a) for a in
                (math.tau * i / n for i in range(n))]
        bm = bmesh.new()
        bawah = [bm.verts.new((r * math.cos(a), r * math.sin(a), 0)) for r, a in tepi]
        atas = [bm.verts.new((r * .93 * math.cos(a), r * .93 * math.sin(a), .06)) for r, a in tepi]
        for i in range(n):
            bm.faces.new((bawah[i], bawah[(i + 1) % n], atas[(i + 1) % n], atas[i]))
        bm.faces.new(atas)
        pasang(bm, 'krem')
        bola(.06, -.03, .06, .22, 'telur*', .75)


def spatula():
    pipa([(0, 0, 0), (1.9, 0, 0)], .07, 'kayu')
    pipa([(1.85, 0, 0), (2.25, 0, 0)], .045, 'abu')
    with Tempat(2.62, 0, 0, rebah=-90):
        lempeng(bulat(.85, .62, .12), -.03, .06, 'hijau', 0)


def panci(x, y, r=.8, t=.95, warna='daun'):
    with Tempat(x, y):
        putaran(0, 0, 0, [(0, 0), (r * .92, 0), (r, .1), (r, t), (r + .05, t), (r + .05, t + .06), (0, t + .06)], warna)
        putaran(0, 0, t + .06, [(r + .02, 0), (r * .86, .13), (r * .45, .25), (0, .29)], warna)
        tabung(0, 0, t + .34, .1, .06, 'krem')
        bola(0, 0, t + .48, .13, 'krem')
        for s in (-1, 1):
            donat(s * (r + .02), 0, t * .72, .17, .055, 'krem', dari=-100 if s > 0 else 80, sampai=100 if s > 0 else 280)


def botol_pompa(x, y):
    with Tempat(x, y):
        putaran(0, 0, 0, [(0, 0), (.5, 0), (.56, .06), (.56, 1.45), (.48, 1.62), (.2, 1.7), (.2, 1.82), (0, 1.82)], 'hijau*')
        putaran(0, 0, .42, [(.565, 0), (.565, .62)], 'krem')
        tabung(0, 0, 1.8, .23, .16, 'krem')
        tabung(0, 0, 1.94, .07, .22, 'krem')
        tabung(0, 0, 2.12, .2, .12, 'krem')
        pipa(lengkung((0, 0, 2.18), (-.25, 0, 2.2), (-.42, 0, 2.2), (-.5, 0, 2.06)), .06, 'krem')


def toples_krim(x, y, r=.55):
    with Tempat(x, y):
        tabung(0, 0, 0, r, .42, 'pucat', .1)
        tabung(0, 0, .4, r * 1.04, .28, 'kunyit', .06)


def tube(x, y, putar=0):
    with Tempat(x, y, putar=putar):
        tabung(0, 0, 0, .27, .3, 'krem')
        n, lapis = 48, []
        bm = bmesh.new()
        for k in range(9):
            t = k / 8
            rx, ry = .36 + .1 * t, .36 * (1 - t) ** .8 + .025
            lapis.append([bm.verts.new((rx * math.cos(math.tau * i / n), ry * math.sin(math.tau * i / n), .3 + 1.35 * t))
                          for i in range(n)])
        for a, b in zip(lapis, lapis[1:]):
            for i in range(n):
                bm.faces.new((a[i], a[(i + 1) % n], b[(i + 1) % n], b[i]))
        bm.faces.new(lapis[0])
        bm.faces.new(lapis[-1])
        pasang(bm, 'kaleng')
        kotak(0, 0, 1.62, .94, .07, .16, 'kaleng', .02)


def barbel(x, y, putar=0):
    with Tempat(x, y, .55, putar=putar):
        pipa([(-.75, 0, 0), (.75, 0, 0)], .1, 'abu')
        for s in (-1, 1):
            for jarak, r, l, w in ((.55, .55, .26, 'hijau'), (.83, .42, .22, 'papan'), (1.03, .16, .14, 'abu')):
                with Tempat(s * jarak, 0, 0, miring=90):
                    tabung(0, 0, -l / 2, r, l, w, .06)


def botol_minum(x, y):
    with Tempat(x, y):
        putaran(0, 0, 0, [(0, 0), (.4, 0), (.46, .08), (.46, .8), (.4, .95), (.4, 1.1), (.46, 1.25), (.46, 1.62), (.36, 1.75), (0, 1.75)], 'daun*')
        tabung(0, 0, 1.74, .38, .28, 'papan', .06)
        donat(0, 0, 2.12, .17, .06, 'papan', tegak=True)


def tali_lompat():
    titik = (lengkung((-1.5, -.9, .06), (-.6, -2.1, .06), (.5, -1.9, .06), (.35, -1.25, .06))
             + lengkung((.35, -1.25, .06), (.2, -.65, .06), (1.0, -.7, .06), (1.75, -1.0, .06))[1:])
    pipa(titik, .05, 'kunyit')
    pipa([(-1.5, -.9, .1), (-1.75, -.5, .1)], .1, 'tinta')
    pipa([(1.75, -1.0, .1), (2.2, -1.15, .1)], .1, 'tinta')


def topi(x, y, z=0, putar=0):
    with Tempat(x, y, z, putar=putar):
        putaran(0, 0, 0, [(.74 * math.cos(a), .82 * math.sin(a)) for a in (math.pi / 2 * i / 14 for i in range(15))],
                'kunyit', tutup=False)
        bola(0, 0, .83, .07, 'bata')
        bm = bmesh.new()
        n = 24
        a = [bm.verts.new((.7 * math.cos(t), -.7 * math.sin(t), .1)) for t in (math.pi * i / n for i in range(n + 1))]
        b = [bm.verts.new((.74 * math.cos(t), -.4 - 1.0 * math.sin(t), .04)) for t in (math.pi * i / n for i in range(n + 1))]
        muka = [bm.faces.new((a[i], a[i + 1], b[i + 1], b[i])) for i in range(n)]
        h = bmesh.ops.extrude_face_region(bm, geom=muka)
        bmesh.ops.translate(bm, vec=(0, 0, .06), verts=[v for v in h['geom'] if isinstance(v, bmesh.types.BMVert)])
        pasang(bm, 'bata')


def tas(x, y, putar=0):
    with Tempat(x, y, putar=putar):
        lempeng([(-.95, 0), (.95, 0), (1.08, 1.75), (-1.08, 1.75)], -.24, .48, 'hijau', .05)
        for yy in (-.27, .27):
            pipa(lengkung((-.45, yy, 1.62), (-.45, yy, 2.75), (.45, yy, 2.75), (.45, yy, 1.62)), .055, 'papan')
        # Logo cincin dan kait versi satu warna.
        donat(0, -.25, .98, .3, .085, 'krem', tegak=True)
        pipa(lengkung((.3, -.27, .98), (.3, -.27, .35), (-.3, -.27, .3), (-.3, -.27, .52)), .08, 'daun')


def headphone(x, y, putar=0):
    with Tempat(x, y, putar=putar, rebah=-12):
        donat(0, 0, .95, .92, .11, 'papan', tegak=True, dari=0, sampai=180)
        donat(0, 0, .95, .86, .07, 'daun', tegak=True, dari=25, sampai=155)
        for s in (-1, 1):
            with Tempat(s * .92, 0, .62, miring=90):
                tabung(0, 0, -.1 if s > 0 else -.14, .46, .24, 'papan', .08)
                tabung(0, 0, -.3 if s > 0 else .08, .38, .22, 'krem', .09)


def ponsel(p=.95, t=1.95, isi='layar!'):
    """Tegak, layar menghadap kamera, berpusat di (0, 0)."""
    lempeng(bulat(p, t, .17), -.06, .12, 'tinta', .03)
    lempeng(bulat(p - .12, t - .12, .12), -.075, .02, isi, 0)


def pengisi_daya(x, y):
    kotak(x, y, 0, .62, .62, .5, 'krem', .1)
    pipa(lengkung((x + .3, y, .2), (x + .9, y - .1, .05), (x + .9, y - .9, .05), (x + .1, y - 1.0, .05)), .045, 'daun')


def lampu(x, y):
    with Tempat(x, y):
        tabung(0, 0, 0, .5, .14, 'papan', .06)
        pipa([(0, 0, .1), (.32, 0, 1.15)], .06, 'papan')
        pipa([(.32, 0, 1.15), (-.35, 0, 1.95)], .06, 'papan')
        bola(.32, 0, 1.15, .11, 'kunyit')
        with Tempat(-.42, 0, 1.95, miring=38):
            putaran(0, 0, -.5, [(.55, 0), (.5, .12), (.24, .5), (.14, .62), (0, .62)], 'kunyit')
            tabung(0, 0, -.5, .5, .03, 'nyala!')


def tanaman(x, y, besar=1.0):
    with Tempat(x, y, skala=besar):
        putaran(0, 0, 0, [(0, 0), (.36, 0), (.5, .62), (.56, .62), (.56, .78), (0, .78)], 'bata')
        tabung(0, 0, .74, .48, .06, 'kayutua', .01)
        for i, (sudut, tinggi, condong) in enumerate(((20, 1.35, .5), (95, 1.6, .38), (165, 1.25, .55), (235, 1.5, .5),
                                                      (310, 1.2, .62), (60, 1.8, .15))):
            a = math.radians(sudut)
            ujung = (condong * 1.5 * math.cos(a), condong * 1.5 * math.sin(a), .75 + tinggi * .8)
            daun(( .1 * math.cos(a), .1 * math.sin(a), .75), ujung, .24, 'hijau' if i % 2 else 'daun')


def daun(pangkal, ujung, lebar, warna):
    p, u = Vector(pangkal), Vector(ujung)
    datar = Vector((u.x - p.x, u.y - p.y, 0))
    samping = Vector((-datar.y, datar.x, 0)).normalized() if datar.length > .01 else Vector((1, 0, 0))
    tengah = p.lerp(u, .5) + Vector((0, 0, .22))
    bm = bmesh.new()
    kiri, inti, kanan = [], [], []
    for i in range(13):
        t = i / 12
        q = p * (1 - t) ** 2 + tengah * 2 * t * (1 - t) + u * t * t
        w = lebar * math.sin(math.pi * min(1, t * .92 + .04)) ** .8
        kiri.append(bm.verts.new(q + samping * w + Vector((0, 0, .06 * w / lebar))))
        inti.append(bm.verts.new(q))
        kanan.append(bm.verts.new(q - samping * w + Vector((0, 0, .06 * w / lebar))))
    for i in range(12):
        bm.faces.new((kiri[i], inti[i], inti[i + 1], kiri[i + 1]))
        bm.faces.new((inti[i], kanan[i], kanan[i + 1], inti[i + 1]))
    h = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])
    bmesh.ops.translate(bm, vec=(0, 0, -.03), verts=[v for v in h['geom'] if isinstance(v, bmesh.types.BMVert)])
    pasang(bm, warna)


def botol_susu(x, y):
    with Tempat(x, y):
        putaran(0, 0, 0, [(0, 0), (.4, 0), (.46, .08), (.44, .6), (.46, 1.2), (.38, 1.32), (0, 1.32)], 'krem*')
        putaran(0, 0, .1, [(.465, 0), (.455, .42)], 'pucat')
        tabung(0, 0, 1.3, .42, .24, 'daun', .06)
        putaran(0, 0, 1.54, [(.32, 0), (.28, .1), (.13, .2), (.12, .34), (.06, .42), (0, .43)], 'kunyit')


def balok(x, y, z, putar, warna, sisi=.72):
    with Tempat(x, y, z, putar=putar):
        kotak(0, 0, 0, sisi, sisi, sisi, warna, .07)
        donat(0, -sisi / 2, sisi / 2, .17, .045, 'krem', tegak=True)


def stoples_sambal(x, y):
    with Tempat(x, y):
        putaran(0, 0, 0, [(0, 0), (.52, 0), (.6, .08), (.6, .95), (.46, 1.1), (0, 1.1)], 'sambal*')
        putaran(0, 0, .26, [(.606, 0), (.606, .5)], 'krem')
        tabung(0, 0, 1.08, .52, .3, 'tinta', .05)


def cabai(x, y, putar):
    with Tempat(x, y, .1, putar=putar):
        titik = lengkung((0, 0, 0), (.35, .12, 0), (.7, .1, 0), (1.0, -.12, 0), 16)
        for i, (a, b) in enumerate(zip(titik, titik[1:])):
            pipa([a, b], .1 * (1 - i / 17) + .012, 'bata')
        pipa(lengkung((0, 0, 0), (-.12, -.03, .02), (-.2, -.02, .06), (-.28, .04, .1)), .035, 'hijau')


def bungkus(x, y, putar=0):
    with Tempat(x, y, putar=putar):
        lempeng([(-.7, 0), (.7, 0), (.76, .3), (.72, 1.5), (.66, 1.8), (-.66, 1.8), (-.72, 1.5), (-.76, .3)], -.2, .4, 'kunyit', .12)
        lempeng(bulat(1.36, .16, .02, 0, 1.86), -.05, .1, 'hijau', .01)
        lempeng([(-.735, .5), (.735, .5), (.725, 1.12), (-.725, 1.12)], -.22, .03, 'krem', 0)
        for i in range(3):
            donat(-.36 + i * .36, -.23, .81, .13, .035, 'hijau', tegak=True)


def buku(z, putar, p, l, t, warna, x=0, y=0):
    with Tempat(x, y, z, putar=putar):
        kotak(0, 0, 0, p, l, .06, warna, .02)
        kotak(0, 0, t - .06, p, l, .06, warna, .02)
        kotak(-.0, -.04, .05, p - .1, l - .1, t - .1, 'krem', .01)
        kotak(0, l / 2 - .03, 0, p, .07, t, warna, .03)


def pensil(x, y, z, putar):
    with Tempat(x, y, z, putar=putar, miring=90):
        putaran(0, 0, -1, [(.09, 0), (.09, 1.7)], 'kunyit', 6, 20)
        putaran(0, 0, .7, [(.09, 0), (.03, .24)], 'kerupuk')
        putaran(0, 0, .94, [(.03, 0), (0, .1)], 'tinta')
        tabung(0, 0, -1.2, .095, .2, 'bata')


def laptop():
    kotak(0, 0, 0, 2.7, 1.8, .12, 'abu', .05)
    kotak(0, .25, .11, 2.35, .95, .03, 'besi', .01)
    kotak(0, -.6, .11, .8, .4, .02, 'pucat', .01)
    with Tempat(0, .86, .1, rebah=-14):
        lempeng(bulat(2.7, 1.75, .12, 0, .9), 0, .09, 'abu', .03)
        lempeng(bulat(2.5, 1.52, .05, 0, .93), -.02, .03, 'krem', 0)
        lempeng(bulat(2.5, .26, .05, 0, 1.56), -.03, .02, 'hijau', 0)
        lempeng(bulat(1.0, .82, .06, -.62, .86), -.035, .02, 'pucat', 0)
        for i, l in enumerate((.95, .75, .85, .5)):
            lempeng(bulat(l, .1, .04, .1 + l / 2, 1.18 - i * .23), -.035, .02, 'daun' if i == 3 else 'abu', 0)


def kardus(x=0, y=0, putar=0, buka=True):
    with Tempat(x, y, putar=putar):
        kotak(0, 0, 0, 1.9, 1.5, 1.2, 'kardus', .02)
        kotak(0, -.76, .72, .34, .02, .48, 'kerupuk', 0)
        kotak(-.55, -.757, .2, .5, .02, .3, 'krem', 0)
        if buka:
            kotak(0, 0, 1.195, 1.78, 1.38, .02, 'kayutua', 0)
            for s in (-1, 1):
                with Tempat(0, s * .74, 1.2, rebah=s * 38):
                    kotak(0, s * .34, 0, 1.86, .68, .04, 'kardus', .01)
        else:
            kotak(0, 0, 1.2, .34, 1.5, .02, 'kerupuk', 0)


# ---------------------------------------------------------------- latar cerita

def kaleng_kerupuk(x, y, putar=0, isi='kerupuk'):
    """Kaleng warung dengan jendela bulat. Isinya kerupuk atau uang logam."""
    with Tempat(x, y, putar=putar):
        kotak(0, 0, 0, 1.7, 1.5, 1.9, 'kaleng', .12)
        kotak(0, 0, 1.88, 1.5, 1.3, .14, 'krem', .06)
        tabung(0, 0, 2.0, .5, .16, 'kaleng', .05)
        donat(0, 0, 2.2, .16, .045, 'krem', tegak=True)
        with Tempat(0, -.76, .98, rebah=90):
            tabung(0, 0, -.02, .58, .04, 'layar', .01)
        donat(0, -.78, .98, .58, .085, 'krem', tegak=True)
        if isi == 'uang':
            for i, (px, pz, miring) in enumerate(((-.3, .68, 20), (.02, .62, -10), (.32, .7, 30), (-.16, .88, -25),
                                                  (.2, .92, 12), (-.38, .95, 40), (.02, 1.08, -5))):
                with Tempat(px, -.79 - .012 * i, pz, rebah=90 + miring * .3, miring=miring * .2):
                    uang(0, 0, 0, .17)
        else:
            for i, (px, pz) in enumerate(((-.3, .7), (.05, .66), (.34, .74), (-.12, .92), (.22, .98), (-.34, 1.0))):
                donat(px, -.8, pz, .13, .055, 'kerupuk', tegak=True)


def uang(x, y, z, r=.3, t=.08):
    with Tempat(x, y, z):
        tabung(0, 0, 0, r, t, 'kunyit', .02)
        donat(0, 0, t, r * .72, r * .06, 'telur')


def tumpukan_uang(x, y, jumlah, r=.36):
    for i in range(jumlah):
        uang(x + .035 * math.sin(i * 2.1), y + .035 * math.cos(i * 1.7), i * .13, r, .12)


def struk(x, y, putar=0, tinggi=2.2):
    """Kertas struk yang melengkung keluar dari gulungannya."""
    with Tempat(x, y, putar=putar):
        titik = lengkung((0, .5, .02), (0, -.1, .02), (0, .1, tinggi * .5), (0, .22, tinggi), 20)
        bm = bmesh.new()
        l = .62
        kiri = [bm.verts.new((-l, t.y, t.z)) for t in titik]
        kanan = [bm.verts.new((l, t.y, t.z)) for t in titik]
        for i in range(len(titik) - 1):
            bm.faces.new((kiri[i], kanan[i], kanan[i + 1], kiri[i + 1]))
        h = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])
        bmesh.ops.translate(bm, vec=(0, .03, 0), verts=[v for v in h['geom'] if isinstance(v, bmesh.types.BMVert)])
        pasang(bm, 'krem')
        for i, (p, w) in enumerate(((.8, 'hijau'), (.95, 'abu'), (.7, 'abu'), (.9, 'abu'), (.55, 'daun'))):
            z = tinggi * (.9 - i * .125)
            y_ = min(titik, key=lambda t: abs(t.z - z)).y
            lempeng(bulat(p, .1, .04, -.48 + p / 2, z), y_ - .03, .02, w, 0)


def lampu_cincin(x, y, tinggi=3.1, putar=0, r=.72):
    """Lampu cincin dengan ponsel di tengahnya. Cincinnya sama dengan logo."""
    with Tempat(x, y, putar=putar):
        for sudut in (90, 210, 330):
            a = math.radians(sudut)
            pipa([(0, 0, .75), (.72 * math.cos(a), .72 * math.sin(a), .05)], .05, 'tinta')
        pipa([(0, 0, .5), (0, 0, tinggi - r - .05)], .06, 'tinta')
        donat(0, 0, tinggi, r, .13, 'krem', tegak=True)
        donat(0, -.07, tinggi, r, .085, 'nyala!', tegak=True)
        pipa([(0, .02, tinggi - r), (0, .02, tinggi - .3)], .04, 'tinta')
        with Tempat(0, -.02, tinggi, skala=.52):
            ponsel()


def bangku(x, y, warna='daun', putar=0, t=1.0):
    """Bangku plastik warung."""
    with Tempat(x, y, putar=putar):
        for sx in (-1, 1):
            for sy in (-1, 1):
                pipa([(sx * .5, sy * .5, .06), (sx * .38, sy * .38, t - .05)], .075, warna)
        for sx in (-1, 1):
            pipa([(sx * .46, -.46, t * .42), (sx * .46, .46, t * .42)], .045, warna)
            pipa([(-.46, sx * .46, t * .42), (.46, sx * .46, t * .42)], .045, warna)
        kotak(0, 0, t - .06, 1.0, 1.0, .14, warna, .07)
        tabung(0, 0, t + .065, .13, .02, 'papan', .005)


def kios():
    # Lantai, dinding, dan meja.
    kotak(0, .5, -.18, 7.4, 3.5, .18, 'pucat', .06)
    kotak(0, 1.75, 0, 6.2, .16, 4.9, 'krem', .02)
    for sx in (-1, 1):
        kotak(sx * 3.05, .95, 0, .16, 1.7, 4.1, 'kayu', .03)
        kotak(sx * 3.0, -.35, 0, .16, .16, 4.4, 'kayutua', .03)
    kotak(0, -.15, 0, 5.7, .8, 1.25, 'hijau', .05)
    for i in range(8):
        kotak(-2.45 + i * .7, -.565, .1, .6, .05, 1.0, 'papan' if i % 2 else 'hijau', .02)
    kotak(0, -.18, 1.25, 6.1, 1.1, .13, 'kayu', .04)
    # Rak belakang dan dagangannya.
    for z in (2.0, 3.05):
        kotak(0, 1.45, z, 5.5, .5, .09, 'kayutua', .02)
    with Tempat(-2.2, 1.4, 2.09, skala=.42):
        botol_pompa(0, 0)
        tube(1.25, 0)
        toples_krim(2.4, 0)
    with Tempat(-.7, 1.4, 2.09, skala=.42):
        stoples_sambal(.7, 0)
        stoples_sambal(2.05, 0)
        bungkus(3.8, 0)
        bungkus(5.5, 0)
    with Tempat(2.35, 1.42, 2.09, skala=.34):
        kardus(0, 0, 0, False)
    with Tempat(-2.2, 1.42, 3.14, skala=.4):
        buku(0, 4, 1.5, 1.0, .3, 'hijau', .2)
        buku(.3, -6, 1.4, 1.0, .26, 'kunyit', .2)
        panci(2.4, 0, .62, .5, 'daun')
        botol_minum(4.3, 0)
        botol_susu(5.7, 0)
        topi(7.6, -.1, 0, 10)
    with Tempat(2.2, 1.42, 3.14, skala=.4):
        tanaman(0, 0, .8)
    # Barang di atas meja.
    with Tempat(-2.2, -.2, 1.38, skala=.5):
        kaleng_kerupuk(0, 0, 8)
    with Tempat(2.35, -.2, 1.38, skala=.5):
        tanaman(0, 0)
    # Atap kain bergaris dengan ujung melengkung.
    lebar, n = 6.7, 11
    s = lebar / n
    for i in range(n):
        x = -lebar / 2 + s * (i + .5)
        w = 'krem' if i % 2 else 'hijau'
        bm = bmesh.new()
        a = [(-s / 2, -1.3, 4.35), (s / 2, -1.3, 4.35), (s / 2, 1.0, 5.25), (-s / 2, 1.0, 5.25)]
        bawah = [bm.verts.new((x + p, q, r)) for p, q, r in a]
        atas = [bm.verts.new((x + p, q, r + .1)) for p, q, r in a]
        bm.faces.new(bawah)
        bm.faces.new(atas)
        for k in range(4):
            bm.faces.new((bawah[k], bawah[(k + 1) % 4], atas[(k + 1) % 4], atas[k]))
        pasang(bm, w, halus=False)
        lengkungan = [(x + s / 2 * math.cos(math.radians(d)), 4.12 + s / 2 * math.sin(math.radians(d)))
                      for d in range(180, 361, 15)]
        lempeng([(x + s / 2, 4.44), (x - s / 2, 4.44), *lengkungan], -1.35, .07, w, 0)
    kotak(0, 1.05, 5.17, lebar + .1, .3, .2, 'daun', .04)
    # Papan nama: cincin dan kait.
    with Tempat(0, .75, 5.3):
        lempeng(bulat(3.3, .95, .16, 0, .62), 0, .14, 'krem', .03)
        tulisan('gandengin', .0, -.02, .64, .62, 'hijau')
    for sx in (-1, 1):
        kotak(sx * 1.25, .82, 5.15, .1, .1, .35, 'kayutua', .01)


def alat_rekam():
    """Yang berdiri di depan kios: bangku, paket, dan lampu cincin."""
    with Tempat(2.75, -2.35, -.18):
        lampu_cincin(0, 0, 2.75, 20)
    with Tempat(-3.0, -1.75, -.18, skala=.62):
        kardus(0, 0, 14, False)
    with Tempat(-2.95, -1.72, .56, skala=.45):
        kardus(0, 0, -10, False)


def studio():
    # Kertas latar yang menggantung dan melengkung ke lantai.
    for sx in (-1, 1):
        pipa([(sx * 1.95, 1.5, 0), (sx * 1.95, 1.5, 3.7)], .06, 'tinta')
    with Tempat(0, 1.5, 3.6, miring=90):
        tabung(0, 0, -2.0, .16, 4.0, 'kayu', .03)
    titik = [Vector((0, 1.42, 3.6))] + lengkung((0, 1.42, 1.4), (0, 1.4, .3), (0, 1.0, .02), (0, -.5, .02), 24)
    titik.append(Vector((0, -1.0, .02)))
    bm = bmesh.new()
    kiri = [bm.verts.new((-1.65, t.y, t.z)) for t in titik]
    kanan = [bm.verts.new((1.65, t.y, t.z)) for t in titik]
    for i in range(len(titik) - 1):
        bm.faces.new((kiri[i], kanan[i], kanan[i + 1], kiri[i + 1]))
    h = bmesh.ops.extrude_face_region(bm, geom=bm.faces[:])
    bmesh.ops.translate(bm, vec=(0, .03, -.01), verts=[v for v in h['geom'] if isinstance(v, bmesh.types.BMVert)])
    pasang(bm, 'pucat')
    bangku(0, .25, 'hijau', 12, 1.05)
    with Tempat(.02, .22, 1.13, skala=.58):
        botol_pompa(-.45, .1)
        toples_krim(.55, -.2)
    lampu_cincin(2.0, -1.7, 3.0, -35)
    with Tempat(-2.1, -.7, 0, skala=.6):
        kardus(0, 0, 25, True)


def surat():
    """Kotak pos dan satu surat yang belum masuk."""
    pipa([(0, 0, .16), (0, 0, 1.5)], .13, 'kayutua')
    tabung(0, 0, 0, .5, .12, 'papan', .04)
    n, l = 24, 1.9
    bm = bmesh.new()
    profil = [(-.62, 0), (.62, 0), (.62, .62)] + [(.62 * math.cos(math.pi * i / n), .62 + .62 * math.sin(math.pi * i / n))
                                                  for i in range(1, n)] + [(-.62, .62)]
    muka = bm.faces.new([bm.verts.new((x, -l / 2, 1.5 + z)) for x, z in profil])
    h = bmesh.ops.extrude_face_region(bm, geom=[muka])
    bmesh.ops.translate(bm, vec=(0, l, 0), verts=[v for v in h['geom'] if isinstance(v, bmesh.types.BMVert)])
    pasang(bm, 'hijau')
    lempeng([(x * .88, 1.56 + z * .92) for x, z in profil], -l / 2 - .03, .05, 'papan', 0)
    kotak(.66, -.2, 2.05, .06, .1, .95, 'krem', .02)
    kotak(.66, -.42, 2.75, .06, .5, .3, 'krem', .02)
    with Tempat(-.02, -1.25, 1.78, rebah=-18, miring=-5):
        amplop(0, 0)


def amplop(x, z):
    with Tempat(x, 0, z):
        lempeng(bulat(1.6, 1.0, .06, 0, .5), -.03, .06, 'krem', .01)
        lempeng([(-.77, .97), (.77, .97), (0, .42)], -.05, .02, 'kerupuk', 0)
        lempeng(bulat(.26, .32, .03, .56, .27), -.05, .02, 'daun', 0)
        donat(.56, -.055, .27, .07, .02, 'krem', tegak=True)


def putus():
    """Dua ujung kabel yang belum bergandengan."""
    pipa(lengkung((-3.0, .9, .14), (-1.6, 1.6, .14), (-2.2, -.6, .14), (-.95, -.2, .3)), .11, 'hijau')
    with Tempat(-.95, -.2, .3, miring=90):
        tabung(0, 0, -.05, .2, .3, 'papan', .05)
        tabung(0, 0, .2, .34, .75, 'hijau', .08)
        for sx in (-1, 1):
            tabung(0, sx * .14, .9, .055, .38, 'abu', .01)
    pipa(lengkung((3.1, -.6, .14), (2.0, -1.6, .14), (2.4, .7, .14), (1.55, .1, .3)), .11, 'kunyit')
    with Tempat(1.55, .1, .3, miring=-90):
        tabung(0, 0, -.05, .2, .3, 'kayutua', .05)
        tabung(0, 0, .2, .36, .72, 'kunyit', .08)
        for sx in (-1, 1):
            tabung(0, sx * .14, .905, .07, .03, 'tinta', .005)


def rak():
    """Rak kosong dan kaca pembesar."""
    for sx in (-1, 1):
        kotak(sx * 1.6, .3, 0, .14, .8, 3.0, 'kayu', .03)
    kotak(0, .68, 0, 3.1, .06, 3.0, 'krem', 0)
    for z in (.15, 1.1, 2.05, 2.92):
        kotak(0, .3, z, 3.3 if z > 2.5 else 3.1, .84 if z > 2.5 else .76, .12, 'kayu', .03)
    with Tempat(-.95, .25, 1.22, skala=.5):
        stoples_sambal(0, 0)
    with Tempat(.9, .25, 2.17, skala=.42):
        tanaman(0, 0)
    kaca_pembesar(.95, -.75, 1.25, 1.0)


def kaca_pembesar(x, y, z, besar):
    with Tempat(x, y, z, skala=besar):
        donat(0, 0, 0, .72, .1, 'hijau', tegak=True)
        with Tempat(0, .02, 0, rebah=90):
            tabung(0, 0, -.02, .7, .03, 'pucat*', .005)
        pipa([(.52, 0, -.52), (.66, 0, -.66)], .08, 'papan')
        pipa([(.7, 0, -.7), (1.22, 0, -1.22)], .13, 'papan')


def caption():
    """Ponsel berisi tulisan, dengan satu baris yang sedang diperiksa."""
    with Tempat(-.35, 0, 1.62, putar=0, miring=0, rebah=-8, skala=1.65):
        ponsel(isi='krem')
        lempeng(bulat(.62, .5, .05, 0, .52), -.09, .02, 'pucat', 0)
        for i, (p, w) in enumerate(((.62, 'abu'), (.5, 'abu'), (.58, 'bata'), (.4, 'abu'))):
            lempeng(bulat(p, .085, .035, -.31 + p / 2, .1 - i * .19), -.09, .02, w, 0)
    kaca_pembesar(.25, -.75, 1.12, .95)
    for i, (p, w) in enumerate(((.7, 'abu'), (.86, 'bata'), (.5, 'abu'))):
        lempeng(bulat(p, .13, .06, -.2 + p / 2, 1.38 - i * .27), -.82, .02, w, 0)


def komisi():
    kaleng_kerupuk(-.35, .4, 10, 'uang')
    tumpukan_uang(1.15, -.1, 7)
    tumpukan_uang(.75, -.85, 3)
    tumpukan_uang(1.75, -.6, 1)
    struk(-1.75, -.1, 12, 1.9)

