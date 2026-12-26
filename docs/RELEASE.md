# Merilis APK

APK diterbitkan di GitHub Releases lewat satu skrip. Skrip menolak APK yang tidak ditandatangani kunci rilis.

## Sekali di tiap laptop

1. Minta berkas kunci (`gandengin-release.jks` dan `signing.properties`) ke pemegangnya. Simpan di luar repo.
2. Masuk ke GitHub CLI: `gh auth login`.

Kunci ini tidak boleh hilang. Tanpa kunci yang sama, HP yang sudah memasang aplikasi tidak bisa memperbaruinya. Simpan salinannya di dua tempat.

## Tiap rilis

1. Naikkan `version` di `frontend/pubspec.yaml`. Angka setelah `+` selalu naik satu.
2. Tulis `frontend/release-notes/<versi>.md` dengan bahasa pengguna.
3. Gabungkan ke `main`, lalu jalankan dari folder `frontend`:

```powershell
$env:GANDENGIN_API = 'https://api.example.com/api/v1'
$env:GANDENGIN_SIGNING = 'D:\folder-di-luar-repo\signing.properties'
.\scripts\release.ps1
.\scripts\release.ps1 -Publish
```

Perintah pertama hanya membangun dan memeriksa. Pasang hasilnya di `build/rilis/` ke HP sebelum menjalankan perintah kedua.

## Mencoba APK di emulator CI

Proses `Uji APK` memasang APK yang sama persis di dua emulator, memperbaruinya dari versi lama, lalu menjalankan alur lengkap dari perkenalan sampai merekam video, mencatat komisi, dan menambah produk. Berkasnya diambil dari rilis draf:

```powershell
gh release create uji-<versi> --draft --title "Uji <versi>" build\rilis\gandengin-<versi>-arm32.apk build\rilis\gandengin-<versi>-arm64.apk build\rilis\SHA256SUMS.txt
gh workflow run uji-apk.yml
```

Tangkapan layarnya ada di bagian Artifacts. Setelah lulus, hapus draf itu dengan `gh release delete uji-<versi>`.
