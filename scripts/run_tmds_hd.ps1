# Compare the pipelined lane against the original TMDS lane. No board required.
$ErrorActionPreference = 'Stop'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_tmds_hd_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
$rtl = @('xilian32_tmds.sv', 'xilian32_tmds_hd.sv')
foreach ($file in $rtl) {
  Copy-Item -LiteralPath "$root/fpga/common/$file" -Destination $out
}
Write-Output $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_tmds_hd' -Sources $rtl
exit 0
