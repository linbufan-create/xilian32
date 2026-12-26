# Each GW2AR pROM holds 2048 bytes. Synchronous outputs settle before the next IN.
param([byte[]]$Payload, [string]$OutputFile)
$ErrorActionPreference = 'Stop'
$banks = [int][Math]::Ceiling($Payload.Length / 2048.0)
$rom = [byte[]]::new(2048 * $banks)
$Payload.CopyTo($rom, 0)
$sv = @(
  '// Auto-generated GW2AR byte stream. Address resets only on system reset.'
  'module xilian32_tn20_image ('
  '  input logic clk_i, rst_ni, read_i,'
  '  output logic [7:0] data_o'
  ');'
  '  logic [14:0] addr_q;'
  '  always_ff @(posedge clk_i or negedge rst_ni) begin'
  "    if (!rst_ni) addr_q <= 15'd0;"
  "    else if (read_i) addr_q <= addr_q + 15'd1;"
  '  end'
  for ($b = 0; $b -lt $banks; $b++) {
    "  logic [31:0] bank_$b;"
    '  pROM #('
    '    .BIT_WIDTH(8),'
    for ($i = 0; $i -lt 64; $i++) {
      $lo = $b * 2048 + $i * 32
      $word = [Convert]::ToHexString([byte[]]$rom[($lo+31)..$lo])
      $end = if ($i -eq 63) { '' } else { ',' }
      "    .INIT_RAM_{0:X2}(256'h{1}){2}" -f $i, $word, $end
    }
    "  ) u_bank_$b ("
    "    .DO(bank_$b), .AD({addr_q[10:0], 3'b000}), .CLK(clk_i),"
    "    .CE(1'b1), .OCE(1'b1), .RESET(1'b0)"
    '  );'
  }
  '  always_comb begin'
  '    case (addr_q[14:11])'
  for ($b = 0; $b -lt $banks; $b++) {
    "      4'd$b`: data_o = bank_${b}[7:0];"
  }
  "      default: data_o = 8'hFF;"
  '    endcase'
  '  end'
  'endmodule : xilian32_tn20_image'
)
Set-Content -LiteralPath $OutputFile -Value $sv -Encoding ascii
