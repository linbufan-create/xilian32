# Exercise generated board RTL through the UART loader up to parallel RGB.
$ErrorActionPreference = 'Stop'
if (!$env:COMPILER_PATH) { $env:COMPILER_PATH = 'C:/msys64/ucrt64/bin/' }
if (!$env:LDFLAGS) { $env:LDFLAGS = '-static' }
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot/prepare_tn20.ps1"
foreach ($mode in '720p60','1080p30') {
  $id = if ($mode -eq '720p60') { 1 } else { 2 }
  $out = Join-Path $root ("build/obj_tn20_${mode}_" + [guid]::NewGuid().ToString('N'))
  $rtl = New-Tn20Project -Root $root -OutputDir $out -Video -VideoMode $mode
  & nasm -f bin "$root/examples/tn20/video_hd.asm" -o "$out/video_hd.bin"
  if ($LASTEXITCODE) { throw 'HD probe assembly failed' }
  $rtl = @('-DXILIAN32_LOADER_TEST',"-DXILIAN32_HD_TEST=$id") +
         @($rtl | Where-Object { $_ -ne 'src/xilian32_tn20_video.sv' })
  Write-Output $out
  Invoke-Tn20Simulation -Root $root -OutputDir $out -Top 'tb_xilian32_tn20_sdram' -Sources $rtl
  if (!(Select-String -LiteralPath "$out/sim.log" -Pattern "^TN20 HD SIM PASS mode $id$" -Quiet)) {
    throw "Missing HD probe pass marker for $mode"
  }
}
exit 0
