# Verify the 320x180 indexed plane and optionally replay one packed RAM image.
param([string]$Snapshot)
$ErrorActionPreference = 'Stop'
if (!$env:COMPILER_PATH) { $env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/' }
if (!$env:LDFLAGS) { $env:LDFLAGS = '-static' }
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
if ($Snapshot) {
  $inputFile = Get-Item -LiteralPath $Snapshot
  if ($inputFile.PSIsContainer -or $inputFile.Length -ne 28800) {
    throw 'Expected exactly 28800 bytes of packed 320x180 indexed pixels'
  }
}
$out = Join-Path $root ('build/obj_video_wide_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
$rtl = foreach ($name in 'font','video','video_wide','video_hd') {
  $file = "xilian32_$name.sv"
  Copy-Item -LiteralPath "$root/fpga/common/$file" -Destination $out
  $file
}
if ($Snapshot) {
  Copy-Item -LiteralPath $inputFile.FullName -Destination "$out/snapshot.bin"
}
Write-Output $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_video_wide' -Sources $rtl
if (!(Select-String -LiteralPath "$out/sim.log" -Pattern '^VIDEO WIDE PASS$' -Quiet)) {
  throw 'Missing wide video pass marker'
}
if ($Snapshot) {
  $ppm = Join-Path $out 'scanout-wide.ppm'
  $header = "P6`n1920 1080`n255`n"
  if ((Get-Item -LiteralPath $ppm).Length -ne (1920*1080*3 + $header.Length)) {
    throw "Incomplete wide scanout: $ppm"
  }
  Write-Output $ppm
}
exit 0
