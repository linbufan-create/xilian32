// scripts/run_video.ps1. Check 480p timing, text and RGB332 samples,
// then decode TMDS symbols and count actual transmitted ones. VIDEO PASS.
module tb_xilian32_video;
  logic clk, rst_n, wr, de, hs, vs;
  logic [15:0] port_addr;
  logic [7:0] data, status;
  logic [23:0] rgb;
  logic [9:0] symbol;
  logic [7:0] sample;
  logic [1:0] ctl;
  logic active;
  int h, v, frames;
  xilian32_video dut (
    .clk_i(clk), .rst_ni(rst_n), .wr_i(wr), .port_i(port_addr), .data_i(data),
    .rgb_o(rgb), .de_o(de), .hs_o(hs), .vs_o(vs), .status_o(status)
  );
  xilian32_tmds enc (
    .clk_i(clk), .rst_ni(rst_n), .de_i(active), .data_i(sample),
    .ctl_i(ctl), .code_o(symbol)
  );
  task automatic step;
    #5 clk = 1'b1;
    #5 clk = 1'b0;
    if (rst_n) begin
      if (de !== (h < 720 && v < 480) || hs !== !(h >= 736 && h < 798) ||
          vs !== !(v >= 489 && v < 495)) $fatal(1, "Timing %0d,%0d", h, v);
      if ((h < 40 || h >= 680 || v >= 480) && rgb !== 0) $fatal(1, "Border");
      h++;
      if (h == 858) begin
        h = 0;
        v++;
        if (v == 525) begin
          v = 0;
          frames++;
        end
      end
    end
  endtask
  task automatic write_port(input logic [15:0] addr, input logic [7:0] value);
    wr = 1'b1;
    port_addr = addr;
    data = value;
    step();
    wr = 1'b0;
  endtask
  task automatic origin;
    while (h != 0 || v != 0) step();
  endtask
  task automatic check_a;
    origin();
    repeat (42) step();
    if (rgb !== 24'h081425) $fatal(1, "A margin");
    step();
    if (rgb !== 24'hDAF6FF) $fatal(1, "A top row");
  endtask
  initial begin
    int rd;
    logic [7:0] word8, decoded;
    logic [9:0] expected;
    clk = 0;
    rst_n = 0;
    wr = 0;
    port_addr = 0;
    data = 0;
    active = 0;
    sample = 0;
    ctl = 0;
    h = 0;
    v = 0;
    frames = 0;
    step();
    rst_n = 1;
    if (status !== 8'hB0) $fatal(1, "Reset");
    for (int i = 0; i < 4; i++) begin
      ctl = i[1:0];
      step();
      case (i)
        0: expected = 10'h354;
        1: expected = 10'h0AB;
        2: expected = 10'h154;
        default: expected = 10'h2AB;
      endcase
      if (symbol !== expected) $fatal(1, "Blanking %d",i);
    end
    rd = 0;
    active = 1;
    for (int i = 0; i < 4096; i++) begin
      sample = i[7:0] ^ {i[11:8],i[11:8]};
      step();
      word8 = symbol[7:0] ^ {8{symbol[9]}};
      decoded = word8 ^ {word8[6:0],1'b0} ^ {{7{!symbol[8]}},1'b0};
      if (decoded !== sample) $fatal(1, "Decode %d",i);
      if ($countones(word8[7:1] ^ word8[6:0]) > 3) $fatal(1, "Transitions");
      rd += 2 * $countones(symbol) - 10;
      if (rd < -8 || rd > 8) $fatal(1, "Disparity %d",rd);
    end
    active = 0;
    write_port(16'h3fb, 8'h80);
    write_port(16'h3f8, "X");
    write_port(16'h3fb, 8'h03);
    write_port(16'h3f8, 8'h1e);
    write_port(16'h3f8, "A");
    check_a();
    write_port(16'h3d0, 3);
    repeat (33) write_port(16'h3f8, 10);
    write_port(16'h3f8, "A");
    repeat (29) write_port(16'h3f8, 10);
    check_a();
    write_port(16'h3d0, 1);
    if (status !== 8'hB0) $fatal(1, "Premature display");
    for (int i = 0; i < 19200; i++) write_port(16'h3d1, i[7:0]);
    if (status !== 8'hB2) $fatal(1, "Full frame");
    write_port(16'h3d0, 1);
    if (status !== 8'hB3) $fatal(1, "Pixel mode");
    origin();
    repeat (858*525) begin
      if (h >= 40 && h < 680 && v < 480) begin
        word8 = 8'((v/4)*160+(h-40)/4);
        step();
        if (rgb !== {word8[7:5],word8[7:5],word8[7:6],
                     word8[4:2],word8[4:2],word8[4:3],{4{word8[1:0]}}})
          $fatal(1, "Pixel %0d,%0d: %h",h-1,v,rgb);
      end else step();
    end
    write_port(16'h3d0, 0);
    check_a();
    $display("VIDEO PASS: %0d frames, 4096 TMDS samples",frames);
    $finish;
  end
endmodule : tb_xilian32_video
