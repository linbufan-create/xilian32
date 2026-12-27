# No board or Gowin primitives needed.
param([string]$Snapshot)
$ErrorActionPreference = 'Stop'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_video_sim_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
$rtl = foreach ($name in 'font','video','tmds') {
  $file = "xilian32_$name.sv"
  Copy-Item "$root/fpga/common/$file" $out
  $file
}
if ($Snapshot) {
  $path = (Get-Item -LiteralPath $Snapshot).FullName
  $size = (Get-Item -LiteralPath $path).Length
  if ($size -notin 4800,19200) { throw 'Expected 4800 text bytes or 19200 RGB332 bytes' }
  $bytes = [IO.File]::ReadAllBytes($path)
  $hex = [Convert]::ToHexString($bytes) -replace '(..)', '$1 '
  Set-Content -LiteralPath "$out/snapshot.hex" -Value @("$size",$hex) -Encoding ascii
}
Write-Output $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_video' -Sources $rtl
if ($Snapshot) {
  $ppm = Join-Path $out 'scanout.ppm'
  if ((Get-Item -LiteralPath $ppm).Length -ne (720 * 480 * 3 + 15)) {
    throw 'Incomplete RTL scanout'
  }
  Write-Output $ppm
}
exit 0
