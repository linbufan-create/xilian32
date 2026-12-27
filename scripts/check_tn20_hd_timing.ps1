# Validate the Gowin HD report before accepting a bitstream. Never infer a
# passing result from a missing table, an ignored constraint or a tool exit code.
param([Parameter(Mandatory)][string]$Report, [switch]$WideDesktop)
$ErrorActionPreference = 'Stop'
$html = Get-Content -LiteralPath $Report -Raw
if ($html -cnotmatch '</html>\s*$') { throw 'Incomplete timing report' }

function Get-HdTimingRows([string]$Section, [int]$Columns) {
  $pattern = '(?s)<a name="' + $Section + '">[^<]+</a></h2>\s*<table[^>]*>(.*?)</table>'
  $table = [regex]::Matches($html, $pattern)
  if ($table.Count -ne 1) { throw "Missing or ambiguous timing table: $Section" }
  foreach ($row in [regex]::Matches($table[0].Groups[1].Value, '(?s)<tr>(.*?)</tr>')) {
    $body = $row.Groups[1].Value
    if ($body -cmatch '^\s*<th') { continue }
    # Gowin omits the closing td on the frequency cell in Clock_Report.
    $cells = foreach ($cell in [regex]::Matches($body, '<td[^>]*>([^<]*)')) {
      $cell.Groups[1].Value.Trim()
    }
    if ($cells.Count -ne $Columns) { throw "Invalid row in $Section" }
    ,$cells
  }
}

function Get-HdTimingRow($Rows, [int]$Column, [string]$Label) {
  $found = @($Rows | Where-Object { $_[$Column] -ceq $Label })
  if ($found.Count -ne 1) { throw "Missing or duplicate timing row: $Label" }
  return $found[0]
}

$summary = @(Get-HdTimingRows STA_Tool_Run_Summary 2)
foreach ($type in 'Setup','Hold') {
  $row = Get-HdTimingRow $summary 0 "Numbers of $type Violated Endpoints"
  if ($row[1] -cne '0') { throw "$type violated endpoints: $($row[1])" }
}

$fast = 'u_pll/CLKOUT.default_gen_clk'
$pixel = 'u_div/CLKOUT.default_gen_clk'
$clocks = @(Get-HdTimingRows Clock_Report 10)
$fmax = @(Get-HdTimingRows Max_Frequency_Report 6)
foreach ($spec in @('clk_27M','Base','27.000',''), @($fast,'Generated','371.250','clk_27M'),
                  @($pixel,'Generated','74.250',$fast)) {
  $name, $kind, $mhz, $master = $spec
  $row = Get-HdTimingRow $clocks 1 $name
  if ($row[2] -cne $kind -or $row[4] -cne $mhz -or $row[8] -cne $master) {
    throw "Incorrect clock definition: $name"
  }
  # The serializer uses dedicated I/O resources and has no fabric Fmax row.
  if ($name -ceq $fast) { continue }
  $row = Get-HdTimingRow $fmax 1 $name
  if ($row[2] -cne "$mhz(MHz)" -or $row[3] -cnotmatch '^([0-9]+\.[0-9]+)\(MHz\)$' -or
      [double]$Matches[1] -lt [double]$mhz -or $row[4] -cnotmatch '^[1-9][0-9]*$') {
    throw "Missing timing coverage or insufficient Fmax: $name"
  }
}

$sdc = @(Get-HdTimingRows SDC_Report 3)
$pins = @('u_video/first','u_video/step','u_video/done','underflow')
if ($WideDesktop) { $pins += 'u_video/g_wide.u_wide/wide' }
if ($sdc.Count -ne (1 + $pins.Count) -or (Get-HdTimingRow $sdc 0 'TC_CLOCK')[1] -cne 'Actived') {
  throw "Expected one active base clock and $($pins.Count) synchronizer constraints"
}
foreach ($pin in $pins) {
  $cmd = "set_false_path -through [get_pins {u_loader/u_board/u_system/$($pin)_sync_q_0_s0/D}]"
  $row = Get-HdTimingRow $sdc 2 $cmd
  if ($row[0] -cne 'TC_FALSE_PATH' -or $row[1] -cne 'Actived') { throw "Inactive path: $pin" }
}

$pulse = @(Get-HdTimingRows MIN_PULSE_WIDTH_TABLE 7)
if ($pulse.Count -ne 10) { throw 'Missing worst-ten pulse width results' }
foreach ($row in $pulse) {
  if ($row[1] -cnotmatch '^[0-9]+\.[0-9]+$') { throw "Invalid pulse width slack: $($row[1])" }
}
Write-Output "TN20 HD TIMING PASS: 27 / 74.25 / 371.25 MHz, $($pins.Count) CDC exceptions, pulse widths"
