# Memasang huruf desain untuk pengguna ini saja, supaya FigCraft menampilkannya dengan benar.
$sumber = Join-Path $PSScriptRoot '..\frontend\assets\fonts'
$tujuan = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
New-Item -ItemType Directory -Force $tujuan | Out-Null
$kunci = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
if (-not (Test-Path $kunci)) { New-Item $kunci -Force | Out-Null }
Get-ChildItem $sumber -Filter *.ttf | ForEach-Object {
  $berkas = Join-Path $tujuan $_.Name
  if (-not (Test-Path $berkas)) { Copy-Item $_.FullName $berkas }
  New-ItemProperty $kunci -Name "$($_.BaseName) (TrueType)" -Value $berkas -PropertyType String -Force | Out-Null
}
Write-Host 'Huruf terpasang. Tutup dan buka lagi FigCraft.'
