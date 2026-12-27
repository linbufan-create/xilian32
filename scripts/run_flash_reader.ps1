# Pin-level NOR reader without vendor primitives.
$ErrorActionPreference = 'Stop'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_flash_reader_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
Copy-Item "$root/fpga/rtl/xilian32_flash_reader.sv" $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_flash_reader' -Sources 'xilian32_flash_reader.sv'
exit 0
