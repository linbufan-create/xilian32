# Verify both dual-clock HD modes. An optional C2 RAM dump produces two PPMs.
param([string]$Snapshot)
$ErrorActionPreference = 'Stop'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_video_hd_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
$rtl = foreach ($name in 'font','video','video_hd') {
  $file = "xilian32_$name.sv"
  Copy-Item -LiteralPath "$root/fpga/common/$file" -Destination $out
  $file
}
if ($Snapshot) {
  $file = Get-Item -LiteralPath $Snapshot
  if ($file.Length -notin 4800,19200) { throw 'Expected 4800 text bytes or 19200 RGB332 bytes' }
  $bytes = [IO.File]::ReadAllBytes($file.FullName)
  $hex = [Convert]::ToHexString($bytes) -replace '(..)', '$1 '
  Set-Content -LiteralPath "$out/snapshot.hex" -Value @($bytes.Length,$hex) -Encoding ascii
}
Write-Output $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_video_hd' -Sources $rtl
if (!(Select-String -LiteralPath "$out/sim.log" -Pattern '^VIDEO HD PASS$' -Quiet)) {
  throw 'Missing HD pass marker'
}
if ($Snapshot) {
  foreach ($height in 720,1080) {
    $width = if ($height -eq 720) { 1280 } else { 1920 }
    $ppm = Join-Path $out "scanout-${height}p.ppm"
    $header = "P6`n$width $height`n255`n"
    if ((Get-Item -LiteralPath $ppm).Length -ne ($width*$height*3 + $header.Length)) {
      throw "Incomplete scanout: $ppm"
    }
    Write-Output $ppm
  }
}
exit 0
