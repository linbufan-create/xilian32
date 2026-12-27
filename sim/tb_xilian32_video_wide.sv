// scripts/run_video_wide.ps1. Five uninterrupted 1080p frames, no RAM preload.
// Independent 6x6 coordinate model, palette and port boundary checks.
// The optional snapshot is displayed and compared after the synthetic pattern.
module tb_xilian32_video_wide;
  localparam int SIZE = 28800;
  localparam logic [15:0] MODE = 16'h03D0;
  localparam logic [15:0] PIXEL = 16'h03D1;
  localparam logic [15:0] WIDE = 16'h03DD;
  localparam logic [15:0] PAIR_DATA = 16'h03DE;
  localparam logic [15:0] SEEK_LOW = 16'h03DF;
  localparam logic [23:0] COLORS [0:15] = '{
    24'h151328,24'h241F40,24'h38315C,24'h54467C,
    24'h7761A5,24'hA185C8,24'hD4B0E5,24'hF7C4DF,
    24'hFF86B7,24'hFFB580,24'hFFE4AC,24'h9BE9D8,
    24'h78B6E8,24'hB3C5EF,24'hE6DEFA,24'hFFFAFF
  };
  logic clk, pclk, rst_n, wr, de, hs, vs, underflow;
  logic [15:0] port_addr;
  logic [7:0] data, status;
  logic [23:0] rgb;
  logic [7:0] reference [0:SIZE-1];
  int frame, dst;

  xilian32_video_hd #(.HD_MODE(2), .WIDE_DESKTOP(1'b1)) dut (
    .clk_i(clk), .pixel_clk_i(pclk), .rst_ni(rst_n), .wr_i(wr),
    .port_i(port_addr), .data_i(data), .status_o(status),
    .rgb_o(rgb), .de_o(de), .hs_o(hs), .vs_o(vs), .underflow_o(underflow)
  );
  initial begin
    clk = 1'b0;
    forever #11 clk = !clk;
  end
  initial begin
    pclk = 1'b0;
    forever #4 pclk = !pclk;
  end
  initial begin
    #120000000;
    $fatal(1, "FAIL wide video timeout");
  end

  task automatic put(input logic [15:0] addr, input logic [7:0] value);
    @(negedge clk);
    port_addr = addr;
    data = value;
    wr = 1'b1;
    @(negedge clk);
    wr = 1'b0;
  endtask
  task automatic check_status(input logic [7:0] expected);
    port_addr = WIDE;
    #1;
    if (status !== expected)
      $fatal(1, "FAIL wide status got %h expected %h",status,expected);
  endtask

  // The mode changes below are requested during active video. Compare every
  // pixel, including both sides of each transition, against the frame's mode.
  initial begin : monitor
    logic [23:0] expected;
    logic [7:0] pair_value;
    frame = -1;
    @(posedge rst_n);
    do @(negedge pclk); while (!de);
    for (frame = 0; frame < 5; frame++) begin
      for (int y = 0; y < 1125; y++) begin
        for (int x = 0; x < 2200; x++) begin
          if (de !== (x < 1920 && y < 1080) || hs !== (x >= 2008 && x < 2052) ||
              vs !== (y >= 1084 && y < 1089) || underflow !== 1'b0)
            $fatal(1, "FAIL timing or underflow frame %0d at %0d,%0d",frame,x,y);
          expected = 24'd0;
          if (de) begin
            if (frame == 1 || frame == 3) begin
              pair_value = reference[(y/6)*160 + x/12];
              expected = COLORS[(x/6)%2 == 0 ? pair_value[7:4] : pair_value[3:0]];
            end else if (x >= 240 && x < 1680) begin
              expected = frame == 2 ? 24'hFF00FF : 24'h081425;
            end
          end
          if (rgb !== expected)
            $fatal(1, "FAIL frame %0d at %0d,%0d got %h expected %h",frame,x,y,rgb,expected);
          if (frame == 3 && dst != 0 && de)
            $fwrite(dst,"%c%c%c",rgb[23:16],rgb[15:8],rgb[7:0]);
          @(negedge pclk);
        end
      end
      $display("ok wide frame %0d",frame);
    end
  end

  initial begin : driver
    int src;
    rst_n = 1'b0;
    wr = 1'b0;
    port_addr = 16'd0;
    data = 8'd0;
    dst = 0;
    repeat (8) @(negedge clk);
    rst_n = 1'b1;
    repeat (3) @(negedge clk);
    check_status(8'hE0);
    put(MODE,8'd4);
    repeat (2405) @(negedge clk);
    put(MODE,8'd6);
    wait (frame == 0);
    put(PAIR_DATA,8'hEE);
    put(WIDE,8'd2);
    // Both source axes affect the pair pattern, even across line boundaries.
    for (int i = 0; i < SIZE; i++)
      reference[i] = 8'((i*73) ^ (i/160*19) ^ (i>>6));
    put(SEEK_LOW,8'h7F);
    put(WIDE,8'hF0);
    for (int i = 0; i < SIZE-1; i++) put(PAIR_DATA,reference[i]);
    put(WIDE,8'd1);
    check_status(8'hE0);
    put(PAIR_DATA,reference[SIZE-1]);
    check_status(8'hE2);

    // Seek to byte 28799, wrap to zero, then reject a seek to 28800.
    // The rejected seek must leave byte 1 selected.
    put(SEEK_LOW,8'h7F);
    put(WIDE,8'hF0);
    put(PAIR_DATA,8'h5D);
    put(PAIR_DATA,8'hF4);
    put(SEEK_LOW,8'h80);
    put(WIDE,8'hF0);
    put(PAIR_DATA,8'h3B);
    reference[SIZE-1] = 8'h5D;
    reference[0] = 8'hF4;
    reference[1] = 8'h3B;
    repeat (19200) put(PIXEL,8'hE3);
    put(WIDE,8'd1);
    check_status(8'hE3);
    put(MODE,8'd6);
    check_status(8'hE3);
    wait (frame == 1);
    put(MODE,8'd1);
    check_status(8'hE2);
    wait (frame == 2);

    src = $fopen("snapshot.bin","rb");
    if (src != 0) begin
      if ($fread(reference,src) != SIZE) $fatal(1, "FAIL incomplete wide snapshot");
      $fclose(src);
      put(WIDE,8'd2);
      for (int i = 0; i < SIZE; i++) put(PAIR_DATA,reference[i]);
      dst = $fopen("scanout-wide.ppm","wb");
      if (dst == 0) $fatal(1, "FAIL opening wide scanout");
      $fwrite(dst,"P6\n1920 1080\n255\n");
    end
    put(WIDE,8'd1);
    check_status(8'hE3);
    wait (frame == 3);
    put(WIDE,8'd0);
    check_status(8'hE2);
    put(WIDE,8'd1);
    put(MODE,8'd0);
    check_status(8'hE2);
    wait (frame == 5);
    if (dst != 0) $fclose(dst);
    put(WIDE,8'd1);
    put(MODE,8'd4);
    check_status(8'hE2);
    repeat (2405) @(negedge clk);
    put(WIDE,8'd1);
    put(MODE,8'd5);
    check_status(8'hE2);
    $display("VIDEO WIDE PASS");
    $finish;
  end
endmodule : tb_xilian32_video_wide
