# Check missed line deadlines and mid-transfer resets in both HD modes.
$ErrorActionPreference = 'Stop'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_video_cdc_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
$rtl = foreach ($name in 'font','video','video_hd') {
  $file = "xilian32_$name.sv"
  Copy-Item -LiteralPath "$root/fpga/common/$file" -Destination $out
  $file
}
Write-Output $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_video_cdc' -Sources $rtl
if (!(Select-String -LiteralPath "$out/sim.log" -Pattern '^VIDEO CDC PASS$' -Quiet)) {
  throw 'Missing CDC pass marker'
}
exit 0
