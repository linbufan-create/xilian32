# Generate a self-contained Gowin project under build. No USB programming.
param([string]$GowinShell = 'C:\Tools\Gowin_Education\Gowin_V1.9.11.03_Education_x64\IDE\bin\gw_sh.exe',
      [switch]$Sdram, [switch]$Loader, [switch]$SdCard, [string]$BootImage, [switch]$SdWrite, [switch]$Video, [switch]$FlashReader, [switch]$SlotInstaller, [switch]$UpperSlot,
      [ValidateSet('480p','720p60','1080p30')][string]$VideoMode = '480p', [switch]$WideDesktop,
      [switch]$DesktopSlot, [switch]$GsTls, [switch]$RegBitOps, [switch]$Uart2)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
. "$PSScriptRoot\prepare_tn20.ps1"
$variant = if ($Sdram) { 'sdram' } else { 'board' }
$top = if ($Sdram) { 'xilian32_tn20_sdram' } else { 'xilian32_tn20' }
if ($PSBoundParameters.ContainsKey('VideoMode') -and !$Video) {
  throw 'Use -VideoMode with -Video only'
}
if ($WideDesktop -and $VideoMode -ne '1080p30') { throw 'Use -WideDesktop with -Video -VideoMode 1080p30' }
if ($UpperSlot -and !$SlotInstaller) { throw 'Use -UpperSlot with -SlotInstaller only' }
if ($DesktopSlot -and $UpperSlot) { throw 'Choose either -DesktopSlot or -UpperSlot' }
if ($DesktopSlot -and !$FlashReader -and !$SlotInstaller) {
  throw 'Use -DesktopSlot with -FlashReader or -SlotInstaller'
}
if ($SlotInstaller) {
  if ($BootImage -or $Video -or $SdWrite) { throw 'Installer requires a standalone UART build' }
  $FlashReader = $true
}
if ($BootImage -or $SdWrite -or $Video -or $FlashReader) { $SdCard = $true }
if ($SdCard) { $Loader = $true }
if ($Loader) {
  $variant = if ($SdCard) { 'sdcard' } else { 'loader' }
  $top = 'xilian32_tn20_loader'
}
if ($Video) {
  $variant = if ($VideoMode -eq '480p') { 'video' } else { "video_$VideoMode" }
  if ($WideDesktop) { $variant += '_wide' }
  $top = 'xilian32_tn20_video'
}
if ($SlotInstaller) { $variant = if ($UpperSlot) { 'upper' } else { 'installer' } }
if ($DesktopSlot) { $variant += '_slot_c' }
if ($GsTls) { $variant += '_gs' }
if ($RegBitOps) { $variant += '_bits' }
if ($Uart2) { $variant += '_uart2' }
$out = Join-Path $root ("build\obj_tn20_${variant}_" + (Get-Date -Format 'yyyyMMdd_HHmmssfff'))
Write-Output "Project directory $out"
$timing = @{}
if ($Video) { $timing.VideoMode = $VideoMode }
$rtl = New-Tn20Project @timing -Uart2:$Uart2 -GsTls:$GsTls -RegBitOps:$RegBitOps -DesktopSlot:$DesktopSlot -WideDesktop:$WideDesktop -Root $root -OutputDir $out -Sdram:$Sdram -Loader:$Loader -SdCard:$SdCard -BootImage $BootImage -SdWrite:$SdWrite -Video:$Video -FlashReader:$FlashReader -SlotInstaller:$SlotInstaller -UpperSlot:$UpperSlot
$project = @(
  '<?xml version="1.0" encoding="UTF-8"?>'
  '<!DOCTYPE gowin-fpga-project>'
  '<Project>'
  '  <Template>FPGA</Template>'
  '  <Version>5</Version>'
  '  <Device name="GW2AR-18C" pn="GW2AR-LV18QN88C8/I7">gw2ar18c-000</Device>'
  '  <FileList>'
  foreach ($file in $rtl) { '    <File path="' + $file + '" type="file.verilog" enable="1"/>' }
  '    <File path="src/tn20.cst" type="file.cst" enable="1"/>'
  '    <File path="src/tn20.sdc" type="file.sdc" enable="1"/>'
  '  </FileList>'
  '</Project>'
)
$commands = @(
  "open_project {$($out.Replace('\','/'))/xilian32_tn20.gprj}"
  'set_option -synthesis_tool gowinsynthesis'
  'set_option -verilog_std sysv2017'
  if ($FlashReader) { 'set_option -use_mspi_as_gpio 1' }
  "set_option -top_module $top"
  'set rc [catch {run all} msg]'
  'puts "TN20 build rc=$rc msg=$msg"'
  'exit $rc'
)
Set-Content -LiteralPath "$out\xilian32_tn20.gprj" -Value $project -Encoding ascii
Set-Content -LiteralPath "$out\build.tcl" -Value $commands -Encoding ascii
Push-Location -LiteralPath $out
try {
  & $GowinShell "$out\build.tcl" 2>&1 | Tee-Object -FilePath "$out\build.log"
  $file = "$out\impl\pnr\xilian32_tn20.fs"
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $file)) { throw 'No bitstream' }
  if ($VideoMode -ne '480p') {
    & "$PSScriptRoot/check_tn20_hd_timing.ps1" -Report "$out/impl/pnr/xilian32_tn20_tr_content.html" -WideDesktop:$WideDesktop
  }
  Get-FileHash -LiteralPath $file | Format-List
} finally {
  Pop-Location
}
