# lint.ps1 -- Verilator lint for the Xilian-32 RTL. ASCII only.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
# Use verilator_bin.exe directly: the MSYS2 perl wrapper resolves its root
# as /ucrt64 (not visible to the Windows exe) and fails to find its includes.
$verilator = 'C:\msys64\ucrt64\bin\verilator_bin.exe'
$env:VERILATOR_ROOT = 'C:\msys64\ucrt64\share\verilator'
$pkg = Join-Path $root 'rtl\xilian32_pkg.sv'
$decpkg = Join-Path $root 'rtl\xilian32_dec_pkg.sv'
$alu = Join-Path $root 'rtl\xilian32_alu.sv'
$rf  = Join-Path $root 'rtl\xilian32_regfile.sv'
$dec = Join-Path $root 'rtl\xilian32_decoder.sv'
$mem = Join-Path $root 'rtl\xilian32_mem.sv'
$muldiv = Join-Path $root 'rtl\xilian32_muldiv.sv'
$uart = Join-Path $root 'rtl\xilian32_uart16550.sv'
$bootrom = Join-Path $root 'rtl\xilian32_boot_rom.sv'
$pic = Join-Path $root 'rtl\xilian32_pic8259.sv'
$pit = Join-Path $root 'rtl\xilian32_pit8254.sv'
$core = Join-Path $root 'rtl\xilian32_core.sv'
$mmu  = Join-Path $root 'rtl\xilian32_mmu.sv'
$tlb  = Join-Path $root 'rtl\xilian32_tlb.sv'
$ram = Join-Path $root 'rtl\xilian32_bringup_ram.sv'
$soc = Join-Path $root 'rtl\xilian32_soc.sv'
$fail = 0

Write-Output '== lint xilian32_alu =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_alu $pkg $alu
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_regfile =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_regfile $rf
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_tlb =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tlb $tlb
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_core =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_core $pkg $decpkg $alu $dec $mem $muldiv $mmu $tlb $core
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_uart16550 =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_uart16550 $uart
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_bringup_ram =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_bringup_ram $pkg $ram
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_boot_rom =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_boot_rom $bootrom
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_pic8259 =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_pic8259 $pic
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_pit8254 =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_pit8254 $pit
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_soc =='
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_soc $pkg $decpkg $alu $dec $mem $muldiv $mmu $tlb $core $ram $uart $bootrom $pic $pit $soc
if ($LASTEXITCODE -ne 0) { $fail = 1 }

Write-Output '== lint xilian32_tn20 =='
. "$PSScriptRoot\prepare_tn20.ps1"
$out = Join-Path $root ('build\obj_tn20_lint_' + (Get-Date -Format 'yyyyMMdd_HHmmssfff'))
$tn20 = New-Tn20Project -Root $root -OutputDir $out
Push-Location -LiteralPath $out
try {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tn20 @tn20
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
} finally {
  Pop-Location
}

Write-Output '== lint xilian32_tn20_sdram =='
$out = Join-Path $root ('build\obj_tn20_sd_lint_' + (Get-Date -Format 'yyyyMMdd_HHmmssfff'))
$sdram = New-Tn20Project -Root $root -OutputDir $out -Sdram
Push-Location -LiteralPath $out
try {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tn20_sdram @sdram
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
} finally {
  Pop-Location
}

Write-Output '== lint xilian32_tn20_loader =='
$out = Join-Path $root ('build\obj_tn20_loader_lint_' + (Get-Date -Format 'yyyyMMdd_HHmmssfff'))
$sdram = New-Tn20Project -Root $root -OutputDir $out -Loader
Push-Location -LiteralPath $out
try {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tn20_loader @sdram
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
} finally {
  Pop-Location
}

Write-Output '== lint SD loader =='
$out = Join-Path $root ('build/obj_sd_lint_' + [guid]::NewGuid().ToString('N'))
$sd = New-Tn20Project -Root $root -OutputDir $out -SdCard
Push-Location -LiteralPath $out
try {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tn20_loader @sd
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
} finally {
  Pop-Location
}

Write-Output '== lint SD loader with COM2 =='
$out = Join-Path $root ('build/obj_uart2_lint_' + [guid]::NewGuid().ToString('N'))
$dual = New-Tn20Project -Root $root -OutputDir $out -SdCard -Uart2
Push-Location -LiteralPath $out
try {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tn20_loader @dual
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
} finally {
  Pop-Location
}

Write-Output '== lint xilian32_platform =='
Push-Location -LiteralPath $root
try {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_platform -f fpga/common/platform.f
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
} finally {
  Pop-Location
}

Write-Output '== lint HD scaler and pipelined TMDS =='
$common = Join-Path $root 'fpga/common'
foreach ($mode in 1,2) {
  & $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_video_hd "-GHD_MODE=$mode" `
    "$common/xilian32_font.sv" "$common/xilian32_video.sv" "$common/xilian32_video_hd.sv"
  if ($LASTEXITCODE -ne 0) { $fail = 1 }
}
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_video_hd -GHD_MODE=2 "-GWIDE_DESKTOP=1'b1" `
  "$common/xilian32_font.sv" "$common/xilian32_video.sv" "$common/xilian32_video_wide.sv" `
  "$common/xilian32_video_hd.sv"
if ($LASTEXITCODE -ne 0) { $fail = 1 }
& $verilator --lint-only -Wall -Wno-UNUSEDPARAM --top-module xilian32_tmds_hd "$common/xilian32_tmds_hd.sv"
if ($LASTEXITCODE -ne 0) { $fail = 1 }

if ($fail -ne 0) { Write-Output 'LINT FAIL'; exit 1 }
Write-Output 'LINT PASS'
exit 0
