# SDHC SPI pin model plus real C program through the 32-bit UART loader.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_sd_sim_' + [guid]::NewGuid().ToString('N'))
$rtl = New-Tn20Project -Root $root -OutputDir $out -SdCard
$guest = & "$PSScriptRoot/build_tn20_c.ps1" -Source "$root/examples/tn20/sd_read.c"
Copy-Item -LiteralPath $guest -Destination "$out/sd.bin"
Copy-Item -LiteralPath "$root/sim/sd_model.svh" -Destination $out
$rtl = @('-DXILIAN32_LOADER_TEST','-DXILIAN32_SD_TEST') + $rtl
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_tn20_sdram' -Sources $rtl
exit 0
