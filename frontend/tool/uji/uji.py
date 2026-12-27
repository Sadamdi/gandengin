"""Mencoba APK rilis di emulator seperti pengguna: perbarui, perkenalan, cari, setujui,
naskah, rekam video, cek caption, komisi, dan produk sendiri.

    python uji.py apk-lama.apk apk-baru.apk 0.3.0 folder-hasil

Berhenti dengan kode 1 begitu satu langkah tidak menemukan yang dicari.
"""

import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

PAKET = "id.pecuteyay.gandengin"
LAMA, BARU, VERSI = sys.argv[1:4]
HASIL = Path(sys.argv[4])
nomor = 0


def adb(*perintah: str, batas: int = 90) -> str:
    return subprocess.run(["adb", *perintah], capture_output=True, timeout=batas).stdout.decode("utf8", "ignore")


def isi_layar() -> list[tuple[str, list[int], str]]:
    adb("shell", "uiautomator dump /data/local/tmp/layar.xml")
    xml = adb("shell", "cat /data/local/tmp/layar.xml")
    if "<?xml" not in xml:
        return []
    hasil = []
    for simpul in ET.fromstring(xml[xml.index("<?xml") :]).iter("node"):
        teks = simpul.get("content-desc") or simpul.get("text") or simpul.get("hint") or ""
        kotak = [int(n) for n in re.findall(r"-?\d+", simpul.get("bounds", ""))]
        kelas = simpul.get("class", "")
        if teks or kelas.endswith("EditText"):
            hasil.append((teks, kotak, kelas))
    return hasil


def lihat(nama: str) -> None:
    global nomor
    nomor += 1
    gambar = subprocess.run(["adb", "exec-out", "screencap", "-p"], capture_output=True, timeout=60).stdout
    (HASIL / f"{nomor:02}-{nama}.png").write_bytes(gambar)
    print(f"  {nomor:02} {nama}", flush=True)


def gagal(pesan: str) -> None:
    lihat("gagal")
    print("GAGAL:", pesan, [teks[:50] for teks, _, _ in isi_layar()])
    raise SystemExit(1)


def cari(teks: str, detik: int = 40, gulir: bool = False) -> list[int]:
    batas = time.time() + detik
    while time.time() < batas:
        cocok = [(t.lower() != teks.lower(), (k[2] - k[0]) * (k[3] - k[1]), k) for t, k, _ in isi_layar() if teks.lower() in t.lower()]
        if cocok:
            return min(cocok)[2]
        if gulir:
            adb("shell", "input swipe 500 1300 500 800 400")
        time.sleep(1)
    gagal(f"tidak menemukan '{teks}'")
    raise AssertionError


def ketuk(teks: str, **pilihan) -> None:
    kiri, atas, kanan, bawah = cari(teks, **pilihan)
    adb("shell", f"input tap {(kiri + kanan) // 2} {(atas + bawah) // 2}")
    time.sleep(1.5)


def isi(teks: str, ke: int = 0) -> None:
    """Mengetik di kolom isian nomor [ke], dihitung dari atas."""
    kolom = [k for _, k, kelas in isi_layar() if kelas.endswith("EditText")]
    if len(kolom) <= ke:
        gagal(f"tidak ada kolom isian ke-{ke + 1}")
    kotak = kolom[ke]
    adb("shell", f"input tap {(kotak[0] + kotak[2]) // 2} {(kotak[1] + kotak[3]) // 2}")
    time.sleep(1.5)
    adb("shell", "input text " + teks.replace(" ", "%s"))
    time.sleep(1)


def geser(teks: str) -> None:
    kiri, atas, kanan, bawah = cari(teks)
    tengah, lebar = (atas + bawah) // 2, kanan - kiri
    adb("shell", f"input swipe {kiri + lebar // 12} {tengah} {kanan - 4} {tengah} 900")


def buka() -> None:
    """Tanpa -W: di Android 14 perintahnya bisa menunggu selamanya setelah data
    aplikasi dihapus. Yang memastikan aplikasinya terbuka adalah cari() sesudahnya."""
    adb("shell", f"am start -n {PAKET}/.MainActivity")


def versi() -> str:
    return re.search(r"versionName=(\S+)", adb("shell", f"dumpsys package {PAKET}"))[1]


def cari_program() -> None:
    isi("alat masak untuk anak kos")
    adb("shell", "input keyevent 66")
    time.sleep(2)
    lihat("agent-bekerja")
    cari("program cocok", detik=120)
    time.sleep(2)


def masuk_coba(nama: str) -> None:
    ketuk("Coba tanpa daftar")
    isi(nama)
    ketuk("Mulai mencoba")
    cari("Mau promosi apa hari ini?", detik=60)


def main() -> None:
    HASIL.mkdir(parents=True, exist_ok=True)
    adb("shell", "settings put secure show_ime_with_hard_keyboard 0")
    # Peluncur emulator kadang macet. Macetnya Gandengin tetap diperiksa di akhir.
    adb("shell", "settings put global hide_error_dialogs 1")
    if any("isn't responding" in teks for teks, _, _ in isi_layar()):
        ketuk("Wait")

    print("Memperbarui dari versi lama")
    assert "Success" in adb("install", LAMA, batas=240)
    buka()
    cari("Lewati", detik=90)
    time.sleep(3)
    ketuk("Lewati")
    masuk_coba("Rani Lama")
    lihat("versi-lama")
    pasang = adb("install", "-r", BARU, batas=240)
    assert "Success" in pasang, pasang
    assert versi() == VERSI, versi()
    adb("logcat", "-c")
    buka()
    cari("Mau promosi apa hari ini?", detik=90)
    lihat("diperbarui-tetap-masuk")
    adb("shell", f"pm clear {PAKET}")
    time.sleep(3)

    print("Perkenalan")
    buka()
    cari("Agent yang mencari programnya", detik=90)
    time.sleep(3)
    lihat("perkenalan-1")
    ketuk("Lanjut")
    geser("Geser untuk setuju")
    cari("Begitu caranya")
    lihat("perkenalan-2")
    ketuk("Lanjut")
    time.sleep(3)
    lihat("perkenalan-3")
    ketuk("Mulai pakai")

    print("Akun coba")
    masuk_coba("Rani Uji")
    lihat("beranda")

    print("Mencari program")
    cari_program()
    lihat("hasil")
    ketuk("Dapur Nusa", gulir=True)
    cari("Buat proposal")
    lihat("program")

    print("Proposal dan izin")
    ketuk("Buat proposal")
    isi("Aku membuat video resep murah untuk anak kos")
    ketuk("Tulis draf proposal")
    cari("Minta dikirim", detik=120)
    isi("brand@example.com")
    ketuk("Minta dikirim")
    cari("Periksa sebelum dikirim")
    time.sleep(2)
    lihat("izin")
    geser("Geser kait untuk mengirim")
    time.sleep(1.2)
    lihat("izin-digeser")
    cari("Izinmu tercatat", detik=60)
    lihat("izin-tercatat")
    ketuk("Kembali ke Beranda")

    print("Naskah dan mode baca")
    cari("Mau promosi apa hari ini?")
    cari_program()
    ketuk("Dapur Nusa", gulir=True)
    ketuk("Buat naskah video")
    ketuk("Tulis naskah")
    cari("Rekam", detik=120)
    time.sleep(2)
    lihat("naskah")
    ketuk("Periksa")
    time.sleep(6)
    lihat("naskah-diperiksa")

    print("Caption dan jadwal")
    ketuk("Buat caption", gulir=True)
    cari("Salin caption", detik=60, gulir=True)
    time.sleep(1)
    lihat("caption")
    ketuk("Atur jadwal", gulir=True)
    # Bulan depan, supaya jam bawaannya (19.00) selalu belum lewat.
    ketuk("Bulan berikutnya")
    ketuk("15,")
    lihat("pilih-tanggal")
    ketuk("OKE")
    lihat("pilih-jam")
    ketuk("OKE")
    if any(kelas.endswith("Button") and teks in ("Allow", "Izinkan") for teks, _, kelas in isi_layar()):
        lihat("izin-pengingat")
        ketuk("Allow")
    cari("Tandai sudah tayang", gulir=True)
    time.sleep(1)
    lihat("jadwal")
    if "ScheduledNotificationReceiver" not in adb("shell", "dumpsys alarm"):
        gagal("pengingat tidak terdaftar di Android")
    ketuk("Rekam")
    cari("Jalankan naskah")
    lihat("mode-baca")
    ketuk("Jalankan naskah")
    lihat("hitung-mundur")
    # Isi layar tidak terbaca selagi bergulir, jadi periksa saat sudah berhenti.
    time.sleep(4)
    lihat("naskah-berjalan")
    cari("100, Kemajuan naskah", detik=90)
    lihat("naskah-selesai")

    print("Merekam video")
    for izin in ("CAMERA", "RECORD_AUDIO"):
        adb("shell", f"pm grant {PAKET} android.permission.{izin}")
    ketuk("Nyalakan kamera")
    kiri, atas, kanan, bawah = cari("Mulai merekam")
    tombol = f"input tap {(kiri + kanan) // 2} {(atas + bawah) // 2}"
    time.sleep(2)
    lihat("kamera")
    adb("shell", tombol)
    time.sleep(8)
    lihat("merekam")
    adb("shell", tombol)
    cari("Video tersimpan", detik=60)
    lihat("video-tersimpan")
    video = adb("shell", "content query --uri content://media/external/video/media --projection _data:duration")
    print("  ", video.strip())
    if "Gandengin" not in video:
        gagal("video tidak ada di galeri")
    ketuk("Rekam lagi")
    ketuk("Tutup naskah")

    print("Buka ulang")
    adb("shell", f"am force-stop {PAKET}")
    buka()
    cari("Mau promosi apa hari ini?", detik=60)
    lihat("buka-ulang")

    print("Cek caption dari aplikasi lain")
    bagikan = "am start -a android.intent.action.SEND -t text/plain --es android.intent.extra.TEXT"
    adb("shell", f"{bagikan} 'Dijamin nomor satu dan pasti awet selamanya' -n {PAKET}/.MainActivity")
    ketuk("Periksa caption")
    cari("perlu dilihat", detik=60)
    lihat("cek-caption")
    adb("shell", "input keyevent 4")
    time.sleep(1.5)

    print("Catatan komisi")
    ketuk("Komisi")
    ketuk("Catat komisi pertama")
    isi("Wajan Dapur Nusa")
    isi("1250000", ke=1)
    ketuk("Sudah cair")
    lihat("lembar-komisi")
    ketuk("Simpan", gulir=True)
    cari("Rp1.250.000")
    lihat("komisi")

    print("Surat banding")
    ketuk("Catat komisi")
    isi("Panci Dapur Nusa")
    isi("350000", ke=1)
    ketuk("Ditahan")
    ketuk("Simpan", gulir=True)
    ketuk("Susun surat banding", gulir=True)
    isi("Konten terindikasi tidak asli")
    isi("Videonya saya rekam sendiri di dapur kos", ke=1)
    ketuk("Susun surat")
    cari("Susun ulang", detik=60)
    time.sleep(1)
    lihat("surat-banding")
    adb("shell", "input keyevent 4")
    time.sleep(1.5)

    print("Produk sendiri")
    ketuk("Cari")
    ketuk("Tambah produkmu")
    isi("Serum wajah malam")
    ketuk("Perawatan kulit")
    lihat("lembar-produk")
    ketuk("Simpan produk", gulir=True)
    # Judul dan jenis hanya digabung di kartunya, bukan di formulir yang sedang menutup.
    ketuk("Serum wajah malam\nPerawatan kulit")
    cari("Buat naskah video")
    time.sleep(1)
    lihat("produk-sendiri")
    adb("shell", "input keyevent 4")
    time.sleep(1.5)
    ketuk("Beranda")
    ketuk("Akun")
    cari("Lihat perkenalan lagi", gulir=True)
    lihat("akun")

    rusak = [b for b in adb("logcat", "-b", "crash", "-d").splitlines() if PAKET in b]
    galat = [b for b in adb("logcat", "-d", "-s", "flutter:E", "AndroidRuntime:E").splitlines() if "E " in b]
    # Dua catatan dari emulator, bukan dari aplikasi: pemilihan mode gambar yang
    # berhasil, dan jam layar yang mundur beberapa milidetik lalu dibetulkan mesinnya.
    wajar = ("EGL Error: Success", "Reported frame time is older than the last one; clamping")
    galat = [b for b in galat if not any(w in b for w in wajar)]
    galat += [b for b in adb("logcat", "-d", "-s", "ActivityManager:E").splitlines() if f"ANR in {PAKET}" in b]
    if rusak or galat:
        gagal("\n".join(rusak + galat))
    print("LULUS")


main()
