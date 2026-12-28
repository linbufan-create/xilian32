# Exercise consecutive XL33 guests with a stalled, byte-wide unified RAM.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot\prepare_tn20.ps1"
$out = Join-Path $root ('build\obj_tn20_gs_' + (Get-Date -Format 'yyyyMMdd_HHmmssfff'))
$rtl = New-Tn20Project -Root $root -OutputDir $out -Loader -GsTls
$hex = foreach ($case in 0..11) {
    $image = Join-Path $out "gs$case.bin"
    & nasm -f bin "-DCASE=$case" "$root/examples/tn20/gs.asm" -o $image -l "$out/gs$case.lst"
    if ($LASTEXITCODE -ne 0) { throw "GS guest $case assembly failed" }
    $bytes = [IO.File]::ReadAllBytes($image)
    if ($bytes.Length -ne 256) { throw "GS guest $case must be 256 bytes" }
    foreach ($value in $bytes) { $value.ToString('X2') }
}
Set-Content -LiteralPath "$out/gs.hex" -Value $hex -Encoding ascii
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_tn20_gs' -Sources $rtl
if (!(Select-String -LiteralPath "$out/sim.log" -Pattern '^TN20 GS TEST PASS checks=12$' -Quiet)) {
    throw 'GS tests did not complete'
}
exit 0
