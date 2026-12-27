// scripts/run_tmds_hd.ps1. Compare every symbol with the legacy encoder,
// decode actual outputs and cover each byte at every incoming disparity.
// Success marker: TMDS HD PASS.
module tb_xilian32_tmds_hd;
  localparam int DELAY = 3;
  localparam logic [9:0] CTL_00 = 10'b1101010100;
  logic clk;
  logic rst_n;
  logic de;
  logic [7:0] data;
  logic [1:0] ctl;
  logic [9:0] legacy;
  logic [9:0] symbol;
  logic [9:0] reference [0:DELAY-1];
  logic active [0:DELAY-1];
  logic [7:0] pixel [0:DELAY-1];
  logic [1:0] control [0:DELAY-1];
  logic [255:0] seen [0:8];
  logic [3:0] seen_ctl;
  int disparity;
  int samples;

  xilian32_tmds u_reference (
    .clk_i(clk), .rst_ni(rst_n), .de_i(de), .data_i(data), .ctl_i(ctl), .code_o(legacy)
  );

  xilian32_tmds_hd dut (
    .clk_i(clk), .rst_ni(rst_n), .de_i(de), .data_i(data), .ctl_i(ctl), .code_o(symbol)
  );

  function automatic logic [9:0] control_code(input logic [1:0] value);
    case (value)
      2'b00: return CTL_00;
      2'b01: return 10'b0010101011;
      2'b10: return 10'b0101010100;
      2'b11: return 10'b1010101011;
      default: return 10'bx;
    endcase
  endfunction

  task automatic reset_lane;
    #1 rst_n = 1'b0;
    #1;
    if (symbol !== CTL_00) $fatal(1, "FAIL asynchronous reset: %b", symbol);
    #3 clk = 1'b1;
    #5 clk = 1'b0;
    if (symbol !== CTL_00) $fatal(1, "FAIL held reset");
    disparity = 0;
    for (int i = 0; i < DELAY; i++) begin
      reference[i] = CTL_00;
      active[i] = 1'b0;
      control[i] = 2'b00;
      pixel[i] = 8'd0;
    end
    rst_n = 1'b1;
  endtask

  task automatic check_output;
    logic [7:0] payload;
    logic [7:0] decoded;
    if (symbol !== reference[DELAY-1] || $isunknown(symbol))
      $fatal(1, "FAIL symbol %0d: got %b expected %b", samples, symbol, reference[DELAY-1]);
    if (active[DELAY-1]) begin
      payload = symbol[7:0] ^ {8{symbol[9]}};
      decoded[0] = payload[0];
      for (int i = 1; i < 8; i++) decoded[i] = payload[i] ^ payload[i-1] ^ !symbol[8];
      if (decoded !== pixel[DELAY-1] || $countones(payload[7:1] ^ payload[6:0]) > 3)
        $fatal(1, "FAIL pixel %0d: got %h expected %h", samples, decoded, pixel[DELAY-1]);
      seen[4 + disparity / 2][decoded] = 1'b1;
      disparity += 2 * $countones(symbol) - 10;
      if (disparity < -8 || disparity > 8)
        $fatal(1, "FAIL disparity %0d at sample %0d", disparity, samples);
    end else begin
      if (symbol !== control_code(control[DELAY-1]))
        $fatal(1, "FAIL control %b got %b", control[DELAY-1], symbol);
      seen_ctl[control[DELAY-1]] = 1'b1;
      disparity = 0;
    end
    samples++;
  endtask

  task automatic step(input logic enabled, input logic [7:0] value, input logic [1:0] sync);
    de = enabled;
    data = value;
    ctl = sync;
    #5 clk = 1'b1;
    #5 clk = 1'b0;
    check_output();
    for (int i = DELAY-1; i > 0; i--) begin
      reference[i] = reference[i-1];
      active[i] = active[i-1];
      control[i] = control[i-1];
      pixel[i] = pixel[i-1];
    end
    reference[0] = legacy;
    active[0] = de;
    control[0] = ctl;
    pixel[0] = data;
  endtask

  initial begin
    logic [31:0] random_word;
    logic [7:0] prefix [0:8];
    clk = 1'b0;
    rst_n = 1'b1;
    de = 1'b0;
    data = 8'd0;
    ctl = 2'd0;
    samples = 0;
    seen_ctl = 4'd0;
    for (int i = 0; i < 9; i++) seen[i] = '0;
    reset_lane();
    for (int i = 0; i < 4; i++) step(1'b0, 8'hFF, i[1:0]);
    repeat (5) step(1'b1, 8'h00, 2'b11);
    if (seen_ctl !== 4'hF) $fatal(1, "FAIL control coverage");
    reset_lane();
    step(1'b1, 8'hFF, 2'b10);
    step(1'b0, 8'h55, 2'b01);
    reset_lane();
    repeat (4) step(1'b1, 8'hFF, 2'b10);

    // From zero disparity each prefix produces -8, -6, ..., 8 in order.
    prefix = '{8'd0, 8'd3, 8'd5, 8'd9, 8'd16, 8'd8, 8'd4, 8'd2, 8'd1};
    for (int r = 0; r < 9; r++) begin
      for (int n = 0; n < 256; n++) begin
        step(1'b0, ~n[7:0], n[1:0]);
        step(1'b1, prefix[r], 2'b00);
        step(1'b1, n[7:0], ~n[1:0]);
      end
    end
    repeat (DELAY) step(1'b0, 8'h00, 2'b00);
    for (int i = 0; i < 9; i++) begin
      if (seen[i] !== '1) $fatal(1, "FAIL byte coverage at disparity %0d", (i-4)*2);
    end
    for (int i = 0; i < 256; i++) repeat (256) step(1'b1, i[7:0], i[1:0]);
    random_word = 32'h4319_AC35;
    repeat (250000) begin
      random_word ^= random_word << 13;
      random_word ^= random_word >> 17;
      random_word ^= random_word << 5;
      step(|random_word[12:10], random_word[7:0], random_word[9:8]);
    end
    repeat (DELAY) step(1'b0, 8'h00, 2'b00);
    $display("TMDS HD PASS: %0d symbols, 4 controls, 9 x 256 data cases", samples);
    $finish;
  end
endmodule : tb_xilian32_tmds_hd
