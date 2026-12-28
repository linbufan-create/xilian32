# Exhaustive XL33 register-index sweep and negative controls with raw IA-32 bytes.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot\prepare_tn20.ps1"
$out = Join-Path $root ('build\obj_tn20_bitops_' + (Get-Date -Format 'yyyyMMdd_HHmmssfff'))
$rtl = New-Tn20Project -Root $root -OutputDir $out -Loader -RegBitOps
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_tn20_bitops' -Sources $rtl
foreach ($marker in 'ok REG_BITOPS=0 checks=16','ok REG_BITOPS=1 checks=1104',
                     'TN20 BITOPS TEST PASS enabled=1104 disabled=16') {
    if (!(Select-String -LiteralPath "$out/sim.log" -Pattern "^$marker$" -Quiet)) {
        throw "Missing simulation result: $marker"
    }
}
exit 0
