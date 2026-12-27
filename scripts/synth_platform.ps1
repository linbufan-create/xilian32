# Out-of-context mapping only. No board pins, timing constraints or programming.
param([ValidateSet('gw2a','xc7','cyclonev','all')][string]$Family = 'all',
      [string]$Suite = 'C:\Tools\oss-cad-suite', [switch]$Video)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (Test-Path "$Suite/bin/yosys.exe") { $env:PATH = "$Suite/bin;$Suite/lib;$env:PATH" }
$flows = [ordered]@{
  gw2a = 'synth_gowin -family gw2a -noiopads'
  xc7 = 'synth_xilinx -family xc7 -noiopad'
  cyclonev = 'synth_intel_alm -family cyclonev -noiopad'
}
$out = Join-Path $root ('build/obj_platform_map_' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $out | Out-Null
Push-Location $root
try {
  Write-Output "Reports $out"
  $yosys = (Get-Command yosys -CommandType Application).Source
  & $yosys -V
  if ($LASTEXITCODE -eq -1073741515 -and $IsWindows -and (Test-Path "$Suite/bin/yosys.exe")) {
    # STATUS_DLL_NOT_FOUND. Stage the matching OSS CAD runtime beside the
    # executable only in this build. Do not modify the installed suite.
    Write-Output 'Staging OSS CAD Suite runtime for this build'
    New-Item -ItemType Directory -Path "$out/bin","$out/share" | Out-Null
    Copy-Item "$Suite/bin/yosys.exe","$Suite/bin/yosys-abc.exe" "$out/bin"
    foreach ($dll in 'libgcc_s_seh-1','libwinpthread-1','libstdc++-6','libffi-8',
                     'libreadline8','libtermcap-0','tcl86','zlib1') {
      Copy-Item "$Suite/lib/$dll.dll" "$out/bin"
    }
    Copy-Item "$Suite/share/yosys" "$out/share" -Recurse
    $yosys = "$out/bin/yosys.exe"
    & $yosys -V
  }
  if ($LASTEXITCODE) { throw 'Yosys unavailable' }
  $read = 'read_slang --top xilian32_platform -f fpga/common/platform.f'
  if ($Video) { $read += " -DXILIAN32_VIDEO" }
  foreach ($target in $flows.Keys) {
    if ($Family -ne 'all' -and $Family -ne $target) { continue }
    $cmd = "$read; $($flows[$target]) -top xilian32_platform; check -assert; stat"
    & $yosys -Q -l "$out/$target.log" -p $cmd 2>&1 | Select-Object -Last 14
    if ($LASTEXITCODE) { throw "Mapping failed for $target" }
    Write-Output "Mapped $target"
  }
} finally {
  Pop-Location
}
exit 0
