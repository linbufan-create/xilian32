# No board or Gowin primitives needed.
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
Write-Output $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_video' -Sources $rtl
exit 0
