# Pin-level NOR installer without vendor primitives.
$ErrorActionPreference = 'Stop'
$env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/'
$env:LDFLAGS = '-static'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_slot_installer_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
Copy-Item "$root/fpga/rtl/xilian32_flash_reader.sv" $out
Copy-Item "$root/fpga/rtl/xilian32_slot_installer.sv" $out
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_slot_installer' -Sources @('xilian32_flash_reader.sv','xilian32_slot_installer.sv')
exit 0
