# run_uart_test.ps1 -- build and run the xilian32_uart16550 self-checking test.
# ASCII only. Uses the MSYS2 Verilator binary directly with VERILATOR_ROOT set.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$verilator = 'C:\msys64\ucrt64\bin\verilator_bin.exe'
$env:VERILATOR_ROOT = 'C:\msys64\ucrt64\share\verilator'
$env:PATH = 'C:\msys64\ucrt64\bin;C:\msys64\usr\bin;' + $env:PATH
$obj = Join-Path $root ('build/obj_uart_test_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $obj | Out-Null
$flags = @('-CFLAGS', '-D_GLIBCXX_USE_CXX11_ABI=0 -BC:/msys64/ucrt64/bin/',
           '-LDFLAGS', '-D_GLIBCXX_USE_CXX11_ABI=0 -BC:/msys64/ucrt64/bin/ -static')

$files = @(
  (Join-Path $root 'rtl\xilian32_uart16550.sv'),
  (Join-Path $root 'sim\tb_xilian32_uart16550.sv')
)

Write-Output '== building xilian32_uart16550 test =='
& $verilator --binary --timing -Wno-fatal -Wno-DECLFILENAME -Wno-UNUSED --top-module tb_xilian32_uart16550 --Mdir $obj -o xilian32_uart_smoke.exe --build-jobs 2 @flags @files
if ($LASTEXITCODE -ne 0) { Write-Output 'BUILD FAIL'; exit 1 }

Write-Output '== running xilian32_uart16550 test =='
& (Join-Path $obj 'xilian32_uart_smoke.exe')
if ($LASTEXITCODE -ne 0) { Write-Output 'UART TEST FAIL'; exit 1 }
exit 0
