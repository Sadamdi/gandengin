# Membangun, memeriksa, dan menerbitkan APK. Panduan: docs/RELEASE.md
#
#   $env:GANDENGIN_API = 'https://...'            alamat API publik
#   $env:GANDENGIN_SIGNING = 'D:\...\signing.properties'
#   .\scripts\release.ps1            bangun dan periksa saja
#   .\scripts\release.ps1 -Publish   terbitkan berkas yang sudah dibangun dan dicoba
param([switch]$Publish)

$ErrorActionPreference = 'Stop'
Set-Location (Resolve-Path (Join-Path $PSScriptRoot '..'))
function Fail($pesan) { Write-Host "GAGAL: $pesan" -ForegroundColor Red; exit 1 }

$versi = (Select-String -Path pubspec.yaml -Pattern '^version:\s*(\d+\.\d+\.\d+)\+(\d+)').Matches[0].Groups
$nama = $versi[1].Value
$catatan = "release-notes\$nama.md"
if (-not (Test-Path $catatan)) { Fail "Tulis dulu $catatan." }

if ($Publish) {
  $folder = 'build\rilis'
  $daftar = Join-Path $folder 'SHA256SUMS.txt'
  if (-not (Test-Path $daftar)) { Fail 'Bangun dan coba dulu tanpa -Publish.' }
  $berkas = @(foreach ($baris in Get-Content $daftar) {
    $sidik, $berkasApk = $baris -split '\s+', 2
    $lokasi = Join-Path $folder $berkasApk
    if ($berkasApk -notlike "gandengin-$nama-*") { Fail "Hasil build bukan versi $nama." }
    if ((Get-FileHash $lokasi -Algorithm SHA256).Hash -ne $sidik) { Fail "$berkasApk berubah sejak dibangun." }
    $lokasi
  }) + $daftar
  if (git status --porcelain) { Fail 'Masih ada perubahan yang belum di-commit.' }
  gh release create "v$nama" @berkas --title "Gandengin $nama" --notes-file $catatan --target (git rev-parse HEAD)
  if ($LASTEXITCODE) { Fail 'Rilis tidak terbit.' }
  exit 0
}

if ($env:GANDENGIN_API -notmatch '^https://') { Fail 'Isi GANDENGIN_API dengan alamat HTTPS.' }
if (-not $env:GANDENGIN_SIGNING -or -not (Test-Path $env:GANDENGIN_SIGNING)) { Fail 'Isi GANDENGIN_SIGNING dengan lokasi signing.properties.' }

flutter build apk --release --split-per-abi --target-platform android-arm,android-arm64 "--dart-define=API_BASE_URL=$env:GANDENGIN_API" "--dart-define=APP_VERSION=$nama"
if ($LASTEXITCODE) { Fail 'Build gagal.' }

$sdk = if ($env:ANDROID_HOME) { $env:ANDROID_HOME } else { Join-Path $env:LOCALAPPDATA 'Android\Sdk' }
$apksigner = Get-ChildItem (Join-Path $sdk 'build-tools') -Recurse -Filter apksigner.bat | Sort-Object FullName | Select-Object -Last 1
$resmi = (Get-Content release-cert.sha256 -Raw).Trim()
New-Item -ItemType Directory -Force build\rilis | Out-Null
$berkas = @()
foreach ($abi in @(@('arm64-v8a', 'arm64'), @('armeabi-v7a', 'arm32'))) {
  $asal = "build\app\outputs\flutter-apk\app-$($abi[0])-release.apk"
  $sertifikat = (& $apksigner.FullName verify --print-certs $asal | Select-String 'certificate SHA-256 digest: (\w+)').Matches[0].Groups[1].Value
  if ($sertifikat -ne $resmi) { Fail "$asal tidak ditandatangani dengan kunci rilis." }
  $tujuan = "build\rilis\gandengin-$nama-$($abi[1]).apk"
  Copy-Item $asal $tujuan -Force
  $berkas += $tujuan
}
$sidik = $berkas | ForEach-Object { "$((Get-FileHash $_ -Algorithm SHA256).Hash.ToLower())  $(Split-Path $_ -Leaf)" }
[IO.File]::WriteAllText((Join-Path $PWD 'build\rilis\SHA256SUMS.txt'), ($sidik -join "`n") + "`n")
$berkas += 'build\rilis\SHA256SUMS.txt'
Get-Item $berkas | Select-Object Name, @{ n = 'MB'; e = { [math]::Round($_.Length / 1MB, 1) } } | Format-Table -AutoSize
