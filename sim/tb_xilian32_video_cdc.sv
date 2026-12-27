// scripts/run_video_cdc.ps1. Stall an in-progress line, then reset mid-write.
// Verify the last complete row, black remainder, full recovery and sticky flag.
module tb_xilian32_video_cdc;
  logic done_720, done_1080;
  stall_case #(.MODE(1)) hd (.done_o(done_720));
  stall_case #(.MODE(2)) fhd (.done_o(done_1080));
  initial begin
    wait (done_720 && done_1080);
    $display("VIDEO CDC PASS");
    $finish;
  end
  initial begin
    #60000000;
    $fatal(1, "FAIL CDC timeout");
  end
endmodule : tb_xilian32_video_cdc

module stall_case #(parameter int unsigned MODE = 1) (output logic done_o);
  localparam int W = MODE == 1 ? 1280 : 1920;
  localparam int H = MODE == 1 ? 720 : 1080;
  localparam int HT = MODE == 1 ? 1650 : 2200;
  localparam int VT = MODE == 1 ? 750 : 1125;
  localparam int BORDER = MODE == 1 ? 160 : 240;
  localparam int FIRST_REPEAT = MODE == 1 ? 3 : 5;
  localparam int GLYPH_HEIGHT = MODE == 1 ? 24 : 36;
  logic clk, pclk, paused, rst_n, wr, de, unused_hs, unused_vs, underflow;
  logic [15:0] port_addr;
  logic [7:0] data, unused_status;
  logic [23:0] rgb;

  xilian32_video_hd #(.HD_MODE(MODE)) dut (
    .clk_i(clk), .pixel_clk_i(pclk), .rst_ni(rst_n), .wr_i(wr),
    .port_i(port_addr), .data_i(data), .status_o(unused_status),
    .rgb_o(rgb), .de_o(de), .hs_o(unused_hs), .vs_o(unused_vs),
    .underflow_o(underflow)
  );
  // Slower than nominal. Keep the clock edges distinct even after the stall.
  initial begin
    clk = 1'b0;
    forever begin
      #13;
      if (!paused) clk = !clk;
    end
  end
  initial begin
    pclk = 1'b0;
    forever #4 pclk = !pclk;
  end
  always @(posedge pclk) begin
    if (dut.emit && dut.valid_q && dut.canvas && dut.reading_q == dut.writing_q)
      $fatal(1, "FAIL simultaneous access to the same bank");
  end

  task automatic put(input logic [15:0] addr, input logic [7:0] value);
    @(negedge clk);
    port_addr = addr;
    data = value;
    wr = 1'b1;
    @(negedge clk);
    wr = 1'b0;
  endtask

  task automatic check_writing;
    if (!dut.emit || dut.write_col_q == 10'd0 || dut.write_col_q >= 10'd639)
      $fatal(1, "FAIL missed mid-write injection");
  endtask

  initial begin : check_stall
    logic [23:0] expected;
    logic missed;
    rst_n = 1'b0;
    paused = 1'b0;
    wr = 1'b0;
    done_o = 1'b0;
    port_addr = 16'd0;
    data = 8'd0;
    repeat (5) @(negedge clk);
    rst_n = 1'b1;
    repeat (3) @(negedge clk);
    put(16'h03D0,8'd4);
    repeat (2405) @(negedge clk);
    put(16'h03D0,8'd6);
    put(16'h03D5,8'h40);
    put(16'h03D0,8'd3);
    repeat (2405) @(negedge clk);
    put(16'h03D5,8'h10);
    repeat (80) put(16'h03D2,8'h20);
    do @(negedge pclk); while (!de);
    for (int frame = 0; frame < 2; frame++) begin
      for (int y = 0; y < VT; y++) begin
        for (int x = 0; x < HT; x++) begin
          if (frame == 0 && y == 0 && x == 320) begin
            check_writing();
            paused = 1'b1;
          end
          if (frame == 0 && y == 7 && x == 0) paused = 1'b0;
          missed = frame == 0 && y >= FIRST_REPEAT;
          expected = 24'd0;
          if (!missed && y < H && x >= BORDER && x < W - BORDER)
            expected = y < GLYPH_HEIGHT ? 24'hC03945 : 24'h4068CD;
          if (rgb !== expected || de !== (x < W && y < H) ||
              underflow !== (missed || frame == 1))
            $fatal(1, "FAIL mode %0d frame %0d (%0d,%0d) rgb %h/%h de %b sticky %b",
                   MODE, frame, x, y, rgb, expected, de, underflow);
          @(negedge pclk);
        end
      end
    end
    repeat (320) @(negedge pclk);
    check_writing();
    #2;
    rst_n = 1'b0;
    #1;
    if ({underflow,de,rgb} !== 26'd0) $fatal(1, "FAIL asynchronous reset");
    repeat (5) @(negedge clk);
    rst_n = 1'b1;
    do @(negedge pclk); while (!de);
    repeat (BORDER) @(negedge pclk);
    if (rgb !== 24'h081425 || !de || underflow)
      $fatal(1, "FAIL stale line after reset");
    $display("ok mode %0d stall, blanking, recovery, mid-write reset", MODE);
    done_o = 1'b1;
  end
endmodule : stall_case
