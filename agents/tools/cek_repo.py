"""Memeriksa isi yang tidak boleh masuk repo publik. Jalankan sebelum commit dan push.

    python agents/tools/cek_repo.py            semua berkas yang dilacak atau akan ditambah
    python agents/tools/cek_repo.py --riwayat  ditambah pesan commit cabang ini

Yang dicari: kunci dan sandi, alamat IP, atribusi AI, tanda pisah panjang di dokumen,
nama yang dilarang, dan tautan dokumen yang putus.

Daftar nama yang dilarang (penyedia, model, klien, orang) tidak ditulis di sini, karena
menuliskannya sudah berarti membocorkannya. Simpan satu pola per baris di
agents/knowledge/larangan.local.txt. Berkas itu tidak masuk git.
"""

import re
import subprocess
import sys
from pathlib import Path

AKAR = Path(__file__).resolve().parents[2]
LARANGAN = AKAR / "agents/knowledge/larangan.local.txt"
BUKAN_TEKS = {".png", ".webp", ".jpg", ".ttf", ".woff2", ".jar", ".figcraft", ".ico", ".mp4"}
POLA = {
    "kunci rahasia": r"-----BEGIN [A-Z ]*PRIVATE KEY|\b(?:sk|pk|ghp|gho|github_pat|glpat|xox[bp])[-_][A-Za-z0-9_-]{20,}|\bAKIA[0-9A-Z]{16}|\bAIza[\w-]{30,}",
    "sandi di alamat": r"\b\w+://[^\s:/@\"'`<>]+:(?!sandi\b|password\b|\$)[^\s@\"'`<>]{4,}@",
    "alamat IP": r"\b(?!127\.0\.0\.1|0\.0\.0\.0|10\.0\.|192\.0\.2\.|198\.51\.100\.|203\.0\.113\.)(?:\d{1,3}\.){3}\d{1,3}\b",
    # Dipisah supaya berkas ini tidak menangkap dirinya sendiri.
    "atribusi AI": r"(?i)co-authored" + r"-by:|generated " + r"with \[?\w+|noreply" + r"@(?!github)",
}


def git(*perintah: str) -> str:
    return subprocess.run(["git", "-C", str(AKAR), *perintah], capture_output=True, text=True, encoding="utf8", errors="ignore").stdout


def main() -> None:
    pola = {nama: re.compile(p) for nama, p in POLA.items()}
    if LARANGAN.exists():
        nama = [b.strip() for b in LARANGAN.read_text(encoding="utf8").splitlines() if b.strip() and not b.startswith("#")]
        if nama:
            pola["nama dilarang"] = re.compile("|".join(nama), re.I)
    else:
        print(f"Catatan: {LARANGAN.relative_to(AKAR)} belum ada, jadi nama dilarang tidak diperiksa.")

    temuan = []
    for letak in git("ls-files", "--cached", "--others", "--exclude-standard").splitlines():
        berkas = AKAR / letak
        if not berkas.is_file():
            continue
        if re.search(r"\.local\.|(^|/)\.env(?!\.example)|\.(jks|keystore|pem)$|__pycache__", letak):
            temuan.append((letak, 0, "berkas ini tidak boleh dilacak", ""))
        if berkas.suffix in BUKAN_TEKS or berkas.name in ("pnpm-lock.yaml", "pubspec.lock"):
            continue
        for nomor, baris in enumerate(berkas.read_text(encoding="utf8", errors="ignore").splitlines(), 1):
            for jenis, p in pola.items():
                if (jenis == "alamat IP" and berkas.suffix == ".svg") or (jenis == "nama dilarang" and letak == ".gitignore"):
                    continue
                if m := p.search(baris):
                    temuan.append((letak, nomor, jenis, m.group()[:12] + "..."))
            if berkas.suffix == ".md":
                if "\u2014" in baris:
                    temuan.append((letak, nomor, "tanda pisah panjang", ""))
                for tujuan in re.findall(r"\]\(([^)#\s]+)[^)]*\)", baris):
                    if not re.match(r"\w+:", tujuan) and not (berkas.parent / tujuan).exists():
                        temuan.append((letak, nomor, "tautan putus", tujuan))

    if "--riwayat" in sys.argv:
        for commit in git("log", "origin/main..HEAD", "--format=%h%x00%an <%ae>%n%B%x01").split("\x01"):
            sidik, _, isi = commit.strip().partition("\x00")
            for jenis, p in pola.items():
                if p.search(isi):
                    temuan.append((f"commit {sidik}", 0, jenis, ""))

    for letak, nomor, jenis, isi in temuan:
        print(f"{letak}:{nomor}  {jenis}  {isi}")
    print("Bersih." if not temuan else f"{len(temuan)} temuan.")
    raise SystemExit(1 if temuan else 0)


if __name__ == "__main__":
    main()
