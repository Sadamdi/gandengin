"""Membuat proposal (.docx dan .pdf) dari isi.py.

    python docs/lomba/sumber/buat.py              versi umum, tanpa data pribadi, ke docs/lomba
    LOMBA_DIR=<folder> python docs/lomba/sumber/buat.py   versi lengkap, ke folder itu

Folder pribadi berada di luar repo dan berisi sumber/data.json (nama, NIM, nomor HP, model AI),
sumber/templat/ (cover.docx dan surat.docx dari panitia), dan boleh berisi sumber/gambar/.
Kunci di data.json menimpa data.contoh.json. Surat orisinalitas hanya dibuat di versi lengkap.
Butuh LibreOffice dan `pip install python-docx`. Letaknya bisa diisi lewat env SOFFICE.
"""
import copy, json, os, re, shutil, subprocess, sys
from pathlib import Path
from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH as AL, WD_COLOR_INDEX
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

SINI = Path(__file__).parent
PRIBADI = Path(os.environ["LOMBA_DIR"]) if os.environ.get("LOMBA_DIR") else None
KELUAR = PRIBADI or SINI.parent
D = json.loads((SINI / "data.contoh.json").read_text(encoding="utf8"))
if PRIBADI:
    D |= json.loads((PRIBADI / "sumber/data.json").read_text(encoding="utf8"))
KETUA = D["anggota"][0]
AWALAN = f"SoftDev_{D['tim']}_{KETUA['nama']}" if PRIBADI else "Gandengin"
SOFFICE = os.environ.get("SOFFICE") or shutil.which("soffice") or r"C:\Program Files\LibreOffice\program\soffice.exe"


def letak_gambar(nama):
    """Gambar di folder pribadi didahulukan, misalnya arsitektur yang menyebut nama model."""
    khusus = PRIBADI / "sumber/gambar" / nama if PRIBADI else None
    return str(khusus if khusus and khusus.exists() else SINI / "gambar" / nama)


def tulis(p, teks, ukuran=12, tebal=None, miring=None, huruf="Times New Roman"):
    """**tebal**, _miring_, dan [bagian yang belum diisi] diberi warna kuning."""
    for bagian in re.split(r"(\*\*.+?\*\*|__.+?__|\[(?:Nama|NIM|Perguruan|Nomor|Tanggal)[^\]]*\])", teks):
        if not bagian:
            continue
        b, i, kuning = tebal, miring, False
        if bagian.startswith("**"):
            bagian, b = bagian[2:-2], True
        elif bagian.startswith("__"):
            bagian, i = bagian[2:-2], True
        elif re.match(r"\[(Nama|NIM|Perguruan|Nomor|Tanggal)", bagian):
            kuning = True
        r = p.add_run(bagian)
        r.font.name, r.font.size, r.bold, r.italic = huruf, Pt(ukuran), b, i
        r.font.color.rgb = RGBColor(0, 0, 0)
        r._r.get_or_add_rPr().rFonts.set(qn("w:eastAsia"), huruf)
        if kuning:
            r.font.highlight_color = WD_COLOR_INDEX.YELLOW
    return p


def atur(p, rata=AL.JUSTIFY, spasi=1.5, sebelum=0, sesudah=0, menjorok=0.0, gantung=0.0, kiri=0.0, ikut=False):
    f = p.paragraph_format
    f.alignment, f.line_spacing = rata, spasi
    f.space_before, f.space_after = Pt(sebelum), Pt(sesudah)
    f.left_indent = Cm(kiri + gantung)
    f.first_line_indent = Cm(-gantung if gantung else menjorok)
    f.keep_with_next = ikut
    f.widow_control = True
    return p


class Isi:
    def __init__(self, d):
        self.d = d

    def bab(self, teks, baru=False):
        p = self.d.add_paragraph(style="Heading 1")
        tulis(p, teks, 14, True)
        atur(p, AL.LEFT, sebelum=0 if baru else 8, sesudah=2, ikut=True)
        p.paragraph_format.page_break_before = baru

    def sub(self, teks):
        p = self.d.add_paragraph(style="Heading 2")
        atur(tulis(p, teks, 12, True), AL.LEFT, sebelum=4, ikut=True)

    def par(self, teks, **k):
        k.setdefault("menjorok", 1.0)
        return atur(tulis(self.d.add_paragraph(), teks), **k)

    def butir(self, daftar, nomor=True):
        for i, t in enumerate(daftar, 1):
            atur(tulis(self.d.add_paragraph(), f"{i}.\t{t}" if nomor else t), gantung=0.75)

    def gambar(self, nama, lebar, ket):
        p = self.d.add_paragraph()
        p.add_run().add_picture(letak_gambar(nama), width=Cm(lebar))
        atur(p, AL.CENTER, 1.0, 4, ikut=True)
        atur(tulis(self.d.add_paragraph(), ket), AL.CENTER, 1.5, 0, 4)

    def tabel(self, ket, lebar, baris):
        atur(tulis(self.d.add_paragraph(), ket), AL.CENTER, 1.5, 4, ikut=True)
        t = self.d.add_table(len(baris), len(lebar))
        t.alignment, t.autofit = WD_TABLE_ALIGNMENT.CENTER, False
        pr = t._tbl.tblPr
        for j, l in enumerate(lebar):
            t.columns[j].width = Cm(l)
        batas = OxmlElement("w:tblBorders")
        for sisi in ("top", "bottom", "insideH"):
            e = OxmlElement(f"w:{sisi}")
            for k, v in (("val", "single"), ("sz", "6" if sisi != "insideH" else "4"), ("space", "0"), ("color", "000000" if sisi != "insideH" else "9AA5A0")):
                e.set(qn(f"w:{k}"), v)
            batas.append(e)
        pr.append(batas)
        for i, br in enumerate(baris):
            tr = t.rows[i]._tr.get_or_add_trPr()
            tr.append(OxmlElement("w:cantSplit"))
            if i == 0:
                tr.append(OxmlElement("w:tblHeader"))
            for j, teks in enumerate(br):
                c = t.cell(i, j)
                c.width = Cm(lebar[j])
                atur(tulis(c.paragraphs[0], teks, 12, i == 0 or None), AL.LEFT, 1.5, 0, 0, ikut=i < len(baris) - 1)
                if i == 0:
                    s = OxmlElement("w:shd")
                    for k, v in (("val", "clear"), ("color", "auto"), ("fill", "E6F0EA")):
                        s.set(qn(f"w:{k}"), v)
                    c._tc.get_or_add_tcPr().append(s)
        atur(self.d.add_paragraph(), spasi=1.0).paragraph_format.line_spacing = Pt(6)
        return t


def ganti(p, teks, **k):
    """Mengganti isi paragraf template tanpa mengubah hurufnya."""
    r0 = next(r for r in p.runs if r.text)
    for r in p.runs[1:]:
        if r is not r0 and r.text:
            r._r.getparent().remove(r._r)
    r0.text = ""
    bentuk = copy.deepcopy(r0._r.rPr)
    for bagian in re.split(r"(\[[A-Z][^\]]{2,}\])", teks):
        if not bagian:
            continue
        r = p.add_run(bagian)
        if bentuk is not None:
            if r._r.rPr is not None:
                r._r.remove(r._r.rPr)
            r._r.insert(0, copy.deepcopy(bentuk))
        if bagian.startswith("["):
            r.font.highlight_color = WD_COLOR_INDEX.YELLOW


def nomor_halaman(sek):
    sek.footer.is_linked_to_previous = False
    p = sek.footer.paragraphs[0]
    p.alignment = AL.CENTER
    for jenis, isi in (("begin", None), (None, "PAGE"), ("end", None)):
        r = p.add_run()
        r.font.name, r.font.size = "Times New Roman", Pt(12)
        if jenis:
            e = OxmlElement("w:fldChar")
            e.set(qn("w:fldCharType"), jenis)
        else:
            e = OxmlElement("w:instrText")
            e.text = isi
        r._r.append(e)
    n = OxmlElement("w:pgNumType")
    n.set(qn("w:start"), "1")
    sek._sectPr.append(n)


def pdf(path):
    subprocess.run([SOFFICE, "--headless", "--convert-to", "pdf", "--outdir", str(path.parent), str(path)],
                   check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def sampul_polos():
    d = Document()
    for teks, ukuran, sebelum in (
        (D["judul"], 26, 200), ("Proposal Tech League 2026/27, cabang Software Development", 14, 12),
        (f"Tim {D['tim']}", 14, 6), ("Versi umum. Nama anggota, NIM, dan nama model AI tidak dicantumkan di sini.", 11, 40),
    ):
        atur(tulis(d.add_paragraph(), teks, ukuran, ukuran > 14), AL.LEFT, 1.15, sebelum)
    return d


def sampul_resmi():
    d = Document(PRIBADI / "sumber/templat/cover.docx")
    p = d.paragraphs
    ganti(p[0], D["judul"].upper())
    ganti(p[3], D["tim"].upper())
    ganti(p[22], KETUA["kampus"].upper())
    ganti(p[23], D["kota"].upper())
    d.tables[0].columns[0].width = d.tables[0].cell(0, 0).width = Cm(10)
    for i, sel in enumerate(d.tables[0].cell(0, 0).paragraphs):
        if i < len(D["anggota"]):
            ganti(sel, D["anggota"][i]["nama"])
    return d


def proposal():
    d = sampul_resmi() if PRIBADI else sampul_polos()
    s = d.add_section(WD_SECTION.NEW_PAGE)
    s.page_width, s.page_height = Cm(21), Cm(29.7)
    s.left_margin, s.right_margin, s.top_margin, s.bottom_margin = Cm(4), Cm(3), Cm(3), Cm(3)
    s.footer_distance = Cm(1.5)
    nomor_halaman(s)
    from isi import isi
    isi(Isi(d), D, letak_gambar, tulis, atur, AL)
    d.core_properties.title, d.core_properties.author = D["judul"], D["tim"]
    d.core_properties.comments = ""
    path = KELUAR / f"{AWALAN}_Proposal.docx"
    d.save(path)
    return path


def surat():
    d = Document(PRIBADI / "sumber/templat/surat.docx")
    kolom = [r.cells[1] for r in d.tables[0].rows]
    orang = lambda a: f": {a['nama']}, {a['nim']}, {a['kampus']}"
    for sel, teks in zip(kolom, [f": {D['tim']}", ": Software Development", f": {D['judul']}", orang(KETUA), f": {D['whatsapp']}"]
                         + [orang(a) for a in D["anggota"][1:]]):
        ganti(sel.paragraphs[0], teks)
        for sisa in sel.paragraphs[1:]:
            sisa._p.getparent().remove(sisa._p)
    p = d.paragraphs
    ganti(p[4], p[4].text.replace("[Judul Karya]", D["judul"]))
    ganti(p[5], D["pernyataan_baru"] + " " + D["pernyataan_ai"])
    ganti(p[8], f"{D['kota_ttd']}, {D['tanggal_ttd']}")
    ganti(p[13], f"({KETUA['nama']})")
    d.core_properties.author = D["tim"]
    path = KELUAR / f"{AWALAN}_Orisinalitas.docx"
    d.save(path)
    return path


if __name__ == "__main__":
    sys.path.insert(0, str(SINI))
    for path in (proposal(), surat()) if PRIBADI else (proposal(),):
        pdf(path)
        print(path.name)
