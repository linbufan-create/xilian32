# Directed CMD24 checks with read-only and opt-in instances.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_sd_write_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_sd_write' -Sources @("$root/fpga/rtl/xilian32_sd_spi.sv")
exit 0
