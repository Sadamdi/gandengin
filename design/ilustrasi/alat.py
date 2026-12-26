"""Bahan dua nada, bentuk dasar, dan kamera untuk ilustrasi Gandengin.

Setiap permukaan hanya punya warna terang dan warna bayangan, seperti sablon.
Cahayanya satu, dari kiri atas, sama dengan arsiran maskot di aplikasi.
"""

import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

HURUF = Path(__file__).parents[2] / 'frontend/assets/fonts/BricolageGrotesque-800.ttf'

# Jingga aplikasi sengaja tidak dipakai: di Gandengin warna itu berarti
# "menunggu keputusanmu".
WARNA = {
    'hijau': '#0F7A56', 'daun': '#5CC79A', 'papan': '#0B4B36', 'pucat': '#CFE6D8',
    'krem': '#FFF6E9', 'putih': '#FFFFFF', 'tinta': '#1B2E26', 'abu': '#93A69B',
    'kunyit': '#F0B63F', 'bata': '#C2523A', 'kaleng': '#7DB3C6', 'kayu': '#C58A55',
    'kayutua': '#8F5B36', 'kardus': '#D9A868', 'layar': '#12241D', 'telur': '#FFD15C',
    'besi': '#54655D', 'kerupuk': '#F6DFB0', 'nyala': '#FFF3CF', 'sambal': '#A93A28',
}


def rgb(kode):
    def lurus(c):
        return c / 12.92 if c <= .04045 else ((c + .055) / 1.055) ** 2.4
    return tuple(lurus(int(kode[i:i + 2], 16) / 255) for i in (1, 3, 5))


def bayangan(warna):
    """Warna bayangan condong ke hijau tua, bukan abu-abu."""
    tua = rgb('#0A3A2C')
    return tuple(c * .56 + t * .16 for c, t in zip(warna, tua))


def bahan(nama):
    """`kaleng` biasa, `kaleng*` mengilap, `nyala!` menyala tanpa bayangan."""
    if nama in bpy.data.materials:
        return bpy.data.materials[nama]
    dasar = rgb(WARNA[nama.rstrip('*!')])
    m = bpy.data.materials.new(nama)
    m.use_nodes = True
    pohon = m.node_tree
    pohon.nodes.clear()
    baru, sambung = pohon.nodes.new, pohon.links.new
    keluar, pancar = baru('ShaderNodeOutputMaterial'), baru('ShaderNodeEmission')
    sambung(pancar.outputs[0], keluar.inputs[0])
    if nama.endswith('!'):
        pancar.inputs[0].default_value = (*dasar, 1)
        return m

    def ambang(shader, batas):
        ke_rgb, abu, langkah = baru('ShaderNodeShaderToRGB'), baru('ShaderNodeRGBToBW'), baru('ShaderNodeMath')
        langkah.operation = 'GREATER_THAN'
        langkah.inputs[1].default_value = batas
        sambung(shader.outputs[0], ke_rgb.inputs[0])
        sambung(ke_rgb.outputs[0], abu.inputs[0])
        sambung(abu.outputs[0], langkah.inputs[0])
        return langkah.outputs[0]

    def campur(faktor, a, b):
        c = baru('ShaderNodeMix')
        c.data_type = 'RGBA'
        sambung(faktor, c.inputs[0])
        for soket, isi in ((c.inputs[6], a), (c.inputs[7], b)):
            if isinstance(isi, tuple):
                soket.default_value = (*isi, 1)
            else:
                sambung(isi, soket)
        return c.outputs[2]

    pudar = baru('ShaderNodeBsdfDiffuse')
    pudar.inputs[0].default_value = (1, 1, 1, 1)
    warna = campur(ambang(pudar, .30), bayangan(dasar), dasar)
    if nama.endswith('*'):
        kilap = baru('ShaderNodeBsdfAnisotropic')
        kilap.inputs['Color'].default_value = (1, 1, 1, 1)
        kilap.inputs['Roughness'].default_value = .28
        warna = campur(ambang(kilap, .55), warna, tuple(c + (1 - c) * .62 for c in dasar))
    sambung(warna, pancar.inputs[0])
    return m


def bahan_tanah():
    """Lantai tidak terlihat. Yang tersisa hanya bayangan benda di atasnya."""
    m = bpy.data.materials.new('tanah')
    m.use_nodes = True
    m.surface_render_method = 'BLENDED'
    pohon = m.node_tree
    pohon.nodes.clear()
    baru, sambung = pohon.nodes.new, pohon.links.new
    keluar, pancar, tembus, campur = (baru('ShaderNodeOutputMaterial'), baru('ShaderNodeEmission'),
                                      baru('ShaderNodeBsdfTransparent'), baru('ShaderNodeMixShader'))
    pudar, ke_rgb, abu, langkah = (baru('ShaderNodeBsdfDiffuse'), baru('ShaderNodeShaderToRGB'),
                                   baru('ShaderNodeRGBToBW'), baru('ShaderNodeMath'))
    pancar.inputs[0].default_value = (*rgb('#06281B'), 1)
    pudar.inputs[0].default_value = (1, 1, 1, 1)
    langkah.operation = 'LESS_THAN'
    langkah.inputs[1].default_value = .3
    kali = baru('ShaderNodeMath')
    kali.operation = 'MULTIPLY'
    kali.inputs[1].default_value = .2
    sambung(pudar.outputs[0], ke_rgb.inputs[0])
    sambung(ke_rgb.outputs[0], abu.inputs[0])
    sambung(abu.outputs[0], langkah.inputs[0])
    sambung(langkah.outputs[0], kali.inputs[0])
    sambung(kali.outputs[0], campur.inputs[0])
    sambung(tembus.outputs[0], campur.inputs[1])
    sambung(pancar.outputs[0], campur.inputs[2])
    sambung(campur.outputs[0], keluar.inputs[0])
    return m


# ---------------------------------------------------------------- bentuk

class Tempat:
    """Titik nol sementara, supaya satu benda bisa diletakkan dan diputar utuh."""
    tumpukan = [Matrix()]

    def __init__(self, x=0, y=0, z=0, putar=0, miring=0, rebah=0, skala=1):
        self.m = (Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(putar), 4, 'Z')
                  @ Matrix.Rotation(math.radians(miring), 4, 'Y') @ Matrix.Rotation(math.radians(rebah), 4, 'X')
                  @ Matrix.Scale(skala, 4))

    def __enter__(self):
        self.tumpukan.append(self.tumpukan[-1] @ self.m)

    def __exit__(self, *_):
        self.tumpukan.pop()


def pasang(bm, warna, halus=True, sudut=35):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        f.smooth = halus
    for e in bm.edges:
        e.smooth = len(e.link_faces) == 2 and e.calc_face_angle(0) < math.radians(sudut)
    me = bpy.data.meshes.new('b')
    bm.to_mesh(me)
    bm.free()
    me.materials.append(bahan(warna))
    o = bpy.data.objects.new('b', me)
    o.matrix_world = Tempat.tumpukan[-1].copy()
    bpy.context.scene.collection.objects.link(o)
    return o


def kotak(x, y, z, p, l, t, warna, tumpul=.04):
    """Kotak berpusat di (x, y), beralas di z."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=(p, l, t), verts=bm.verts)
    bmesh.ops.translate(bm, vec=(x, y, z + t / 2), verts=bm.verts)
    if tumpul:
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=min(tumpul, p * .49, l * .49, t * .49), segments=4,
                        profile=.5, affect='EDGES')
    return pasang(bm, warna, sudut=30)


def putaran(x, y, z, profil, warna, n=64, sudut=35, tutup=True):
    """Benda bubut. `profil` berisi (jari-jari, tinggi) dari bawah ke atas."""
    bm = bmesh.new()
    lapis = []
    for r, h in profil:
        if r < 1e-4:
            lapis.append([bm.verts.new((x, y, z + h))])
        else:
            lapis.append([bm.verts.new((x + r * math.cos(math.tau * i / n), y + r * math.sin(math.tau * i / n), z + h))
                          for i in range(n)])
    for a, b in zip(lapis, lapis[1:]):
        for i in range(n):
            titik = [a[i % len(a)], a[(i + 1) % len(a)], b[(i + 1) % len(b)], b[i % len(b)]]
            unik = list(dict.fromkeys(titik))
            if len(unik) > 2:
                bm.faces.new(unik)
    for ujung in (lapis[0], lapis[-1]):
        if tutup and len(ujung) > 2:
            bm.faces.new(ujung)
    return pasang(bm, warna, sudut=sudut)


def tabung(x, y, z, r, t, warna, tumpul=.03):
    k = min(tumpul, r * .5, t * .49)
    lengkung = [(r - k + k * math.sin(a), k - k * math.cos(a)) for a in (i * math.pi / 8 for i in range(5))]
    return putaran(x, y, z, [(0, 0), *lengkung, *[(a, t - b) for a, b in reversed(lengkung)], (0, t)], warna)


def bola(x, y, z, r, warna, gepeng=1):
    return putaran(x, y, z, [(r * math.cos(a), r * gepeng * math.sin(a)) for a in
                             (-math.pi / 2 + math.pi * i / 24 for i in range(25))], warna)


def donat(x, y, z, besar, kecil, warna, tegak=False, dari=0, sampai=360):
    n = 72
    titik = []
    for i in range(n + 1):
        a = math.radians(dari + (sampai - dari) * i / n)
        titik.append((x + besar * math.cos(a), y, z + besar * math.sin(a)) if tegak
                     else (x + besar * math.cos(a), y + besar * math.sin(a), z))
    return pipa(titik, kecil, warna, tutup=sampai - dari == 360)


def pipa(titik, r, warna, tutup=False, n=20):
    """Batang bulat mengikuti titik-titik, dengan ujung membulat."""
    titik = [Vector(t) for t in titik]
    if tutup and (titik[0] - titik[-1]).length < 1e-5:
        titik.pop()
    bm = bmesh.new()
    jumlah = len(titik)
    arah = []
    for i in range(jumlah):
        a = titik[(i - 1) % jumlah] if tutup or i else titik[i]
        b = titik[(i + 1) % jumlah] if tutup or i < jumlah - 1 else titik[i]
        arah.append((b - a).normalized())
    acuan = Vector((0, 0, 1)) if abs(arah[0].z) < .9 else Vector((0, 1, 0))
    samping = arah[0].cross(acuan).normalized()
    lapis = []

    def gelang(pusat, u, v, jari):
        return [bm.verts.new(pusat + (u * math.cos(math.tau * k / n) + v * math.sin(math.tau * k / n)) * jari)
                for k in range(n)]
    for i, (p, d) in enumerate(zip(titik, arah)):
        samping = (samping - d * samping.dot(d)).normalized()
        v = d.cross(samping)
        if not tutup and i == 0:
            for k in range(5):
                s = math.pi / 2 * k / 5
                lapis.append(gelang(p - d * r * math.cos(s), samping, v, max(r * math.sin(s), r * .02)))
        lapis.append(gelang(p, samping, v, r))
        if not tutup and i == jumlah - 1:
            for k in range(4, -1, -1):
                s = math.pi / 2 * k / 5
                lapis.append(gelang(p + d * r * math.cos(s), samping, v, max(r * math.sin(s), r * .02)))
    pasangan = list(zip(lapis, lapis[1:]))
    if tutup:
        pasangan.append((lapis[-1], lapis[0]))
    for a, b in pasangan:
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if not tutup:
        bm.faces.new(lapis[0])
        bm.faces.new(lapis[-1])
    return pasang(bm, warna, sudut=60)


def lengkung(a, b, c, d, n=24):
    """Titik di kurva bezier."""
    a, b, c, d = map(Vector, (a, b, c, d))
    return [a * (1 - t) ** 3 + b * 3 * t * (1 - t) ** 2 + c * 3 * t * t * (1 - t) + d * t ** 3
            for t in (i / n for i in range(n + 1))]


def lempeng(titik, y, tebal, warna, tumpul=.02):
    """Bentuk datar di bidang x-z, ditebalkan ke belakang."""
    bm = bmesh.new()
    muka = bm.faces.new([bm.verts.new((x, y, z)) for x, z in titik])
    baru = bmesh.ops.extrude_face_region(bm, geom=[muka])
    bmesh.ops.translate(bm, vec=(0, tebal, 0), verts=[v for v in baru['geom'] if isinstance(v, bmesh.types.BMVert)])
    if tumpul:
        tepi = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > 1]
        bmesh.ops.bevel(bm, geom=tepi, offset=tumpul, segments=3, profile=.5, affect='EDGES', clamp_overlap=True)
    return pasang(bm, warna, sudut=30)


def bulat(p, t, r, x=0, z=0, n=8):
    """Persegi bersudut bulat untuk `lempeng`, berpusat di (x, z)."""
    hasil = []
    for cx, cz, awal in ((p / 2 - r, t / 2 - r, 0), (-p / 2 + r, t / 2 - r, 90),
                         (-p / 2 + r, -t / 2 + r, 180), (p / 2 - r, -t / 2 + r, 270)):
        for i in range(n + 1):
            a = math.radians(awal + 90 * i / n)
            hasil.append((x + cx + r * math.cos(a), z + cz + r * math.sin(a)))
    return hasil


def tulisan(isi, x, y, z, tinggi, warna, tebal=.02):
    c = bpy.data.curves.new(isi, 'FONT')
    c.body, c.size, c.align_x, c.align_y, c.extrude = isi, tinggi, 'CENTER', 'CENTER', tebal
    c.font = bpy.data.fonts.load(str(HURUF), check_existing=True)
    c.materials.append(bahan(warna))
    o = bpy.data.objects.new(isi, c)
    o.matrix_world = (Tempat.tumpukan[-1] @ Matrix.Translation((x, y, z))
                      @ Matrix.Rotation(math.radians(90), 4, 'X'))
    bpy.context.scene.collection.objects.link(o)


# ---------------------------------------------------------------- foto

def mulai():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = 'BLENDER_EEVEE'
    s.eevee.taa_render_samples = 24
    s.eevee.use_shadows = True
    s.render.film_transparent = True
    s.view_settings.view_transform = 'Standard'
    s.render.image_settings.file_format = 'PNG'
    s.render.image_settings.color_mode = 'RGBA'
    dunia = bpy.data.worlds.new('dunia')
    s.world = dunia
    dunia.use_nodes = True
    dunia.node_tree.nodes['Background'].inputs[1].default_value = 0
    Tempat.tumpukan = [Matrix()]


def foto(keluar, lebar, tinggi, putar=28, tunduk=20, isi=.92, tanah=True, geser=(0, 0), pandang=None):
    """Kamera tanpa perspektif yang membingkai semua benda. `pandang` mengunci lebar bidang."""
    s = bpy.context.scene
    bpy.context.view_layer.update()
    benda = [o for o in s.collection.objects if o.type in {'MESH', 'FONT'}]
    if tanah:
        bm = bmesh.new()
        bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=60)
        me = bpy.data.meshes.new('tanah')
        bm.to_mesh(me)
        bm.free()
        me.materials.append(bahan_tanah())
        lantai = bpy.data.objects.new('tanah', me)
        lantai.location.z = -.002
        s.collection.objects.link(lantai)
    arah = Vector((math.sin(math.radians(putar)) * math.cos(math.radians(tunduk)),
                   -math.cos(math.radians(putar)) * math.cos(math.radians(tunduk)), math.sin(math.radians(tunduk))))
    rot = arah.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    balik = rot.inverted()
    # Mengikuti kamera, jadi cahaya selalu datang dari kiri atas gambar.
    cahaya = (rot.to_3x3() @ Vector((-.5, 1.05, .62))).normalized()
    sudut = [o.matrix_world @ Vector(t) for o in benda for t in o.bound_box]
    if tanah:
        sudut += [t - cahaya * (t.z / cahaya.z) for t in sudut]
    titik = [balik @ t for t in sudut]
    x0, x1 = min(t.x for t in titik), max(t.x for t in titik)
    y0, y1 = min(t.y for t in titik), max(t.y for t in titik)
    rasio = lebar / tinggi
    skala = pandang or max((x1 - x0), (y1 - y0) * rasio) / isi
    kamera = bpy.data.cameras.new('kamera')
    kamera.type = 'ORTHO'
    kamera.ortho_scale = skala if lebar >= tinggi else skala / rasio
    kamera.clip_end = 400
    o = bpy.data.objects.new('kamera', kamera)
    pusat = Vector(((x0 + x1) / 2 + geser[0], (y0 + y1) / 2 + geser[1], 100))
    o.matrix_world = Matrix.Translation(rot @ pusat) @ rot
    s.collection.objects.link(o)
    s.camera = o
    matahari = bpy.data.lights.new('matahari', 'SUN')
    matahari.energy = 3.14
    matahari.angle = 0
    m = bpy.data.objects.new('matahari', matahari)
    m.matrix_world = cahaya.to_track_quat('Z', 'Y').to_matrix().to_4x4()
    s.collection.objects.link(m)
    s.render.resolution_x, s.render.resolution_y = lebar, tinggi
    s.render.filepath = keluar
    bpy.ops.render.render(write_still=True)
