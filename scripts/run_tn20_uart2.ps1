# Check the generated pin map and drive both UARTs through real x86 I/O.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
$out = Join-Path $root ('build/obj_tn20_uart2_' + [guid]::NewGuid().ToString('N'))
$rtl = New-Tn20Project -Root $root -OutputDir $out -Uart2 -Guest 'sim/tests/tn20_uart2.asm'
$pins = Get-Content -LiteralPath "$out/src/tn20.cst"
foreach ($pin in 'IO_LOC "uart_txd_o" 69;', 'IO_LOC "uart_rxd_i" 70;',
                 'IO_LOC "uart2_txd_o" 73;', 'IO_LOC "uart2_rxd_i" 74;') {
  if ($pin -cnotin $pins) { throw "Missing pin: $pin" }
}
Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_tn20_uart2' -Sources $rtl
if (!(Select-String -LiteralPath "$out/sim.log" -Pattern '^TN20 UART2 TEST PASS$' -Quiet)) {
  throw 'Missing UART2 pass marker'
}
exit 0
