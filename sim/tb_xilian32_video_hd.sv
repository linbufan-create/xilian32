// scripts/run_video_hd.ps1. Independent CTA 720p60 and 1080p30 counters.
// Drive only C2 ports. Compare every pixel of text, graphics and text again
// against integer coordinates, hand-coded A/Z glyphs and RGB332 levels.
// Optional replay uses a RAM dump, never a hierarchical RTL memory preload.
module tb_xilian32_video_hd;
  logic done_720, done_1080;
  hd_case #(.MODE(1)) hd720 (.done_o(done_720));
  hd_case #(.MODE(2)) hd1080 (.done_o(done_1080));
  initial begin
    wait (done_720 && done_1080);
    $display("VIDEO HD PASS");
    $finish;
  end
  initial begin
    #400000000;
    $fatal(1, "HD timeout");
  end
endmodule : tb_xilian32_video_hd

module hd_case #(parameter int unsigned MODE = 1) (output logic done_o);
  localparam int W = MODE == 1 ? 1280 : 1920;
  localparam int H = MODE == 1 ? 720 : 1080;
  localparam int HT = MODE == 1 ? 1650 : 2200;
  localparam int VT = MODE == 1 ? 750 : 1125;
  localparam int HS_START = MODE == 1 ? 1390 : 2008;
  localparam int HS_END = MODE == 1 ? 1430 : 2052;
  localparam int VS_START = MODE == 1 ? 725 : 1084;
  localparam int VS_END = MODE == 1 ? 730 : 1089;
  localparam int BORDER = MODE == 1 ? 160 : 240;
  localparam int SCALE = MODE == 1 ? 6 : 9;
  typedef enum {WARMUP, TEXT, PIXELS, REPLAY} plane_e;

  logic clk, pclk, rst_n, wr, de, hs, vs, underflow;
  logic [15:0] port_addr;
  logic [7:0] data, status;
  logic [23:0] rgb;
  int frame, target, dst;
  plane_e plane;

  xilian32_video_hd #(.HD_MODE(MODE)) dut (
    .clk_i(clk), .pixel_clk_i(pclk), .rst_ni(rst_n),
    .wr_i(wr), .port_i(port_addr), .data_i(data), .status_o(status),
    .rgb_o(rgb), .de_o(de), .hs_o(hs), .vs_o(vs), .underflow_o(underflow)
  );

  // 27 MHz and 74.25 MHz in the exact 4:11 ratio, with distinct rising edges.
  initial begin
    clk = 1'b0;
    forever #11 clk = !clk;
  end
  initial begin
    pclk = 1'b0;
    forever #4 pclk = !pclk;
  end

  function automatic logic [7:0] character(input int col, row);
    return (col + 3*row) % 5 < 2 ? "A" : "Z";
  endfunction
  function automatic logic [7:0] attribute(input int col, row);
    return (col + 11*row) % 7 < 3 ? 8'h49 : 8'h6B;
  endfunction
  function automatic logic [23:0] text_color(input int x, y);
    int col, row, gx, gy;
    logic ink;
    col = x / 8;
    row = y / 16;
    gx = x % 8;
    gy = (y / 2) % 8;
    ink = 1'b0;
    if (gx >= 1 && gx <= 5 && gy < 7) begin
      if (character(col,row) == "A") begin
        if (gy == 0) ink = gx >= 2 && gx <= 4;
        else ink = gy == 3 || gx == 1 || gx == 5;
      end else ink = gy == 0 || gy == 6 || gx + gy == 6;
    end
    if (attribute(col,row) == 8'h49) return ink ? 24'hFF6978 : 24'h4068CD;
    return ink ? 24'hFFE277 : 24'h22ABBC;
  endfunction
  function automatic logic [7:0] pattern(input int x, y);
    return 8'((x*37 + y*13) ^ ((x + y*160) >> 5));
  endfunction
  function automatic logic [23:0] expand(input logic [7:0] value);
    // Round the three- and two-bit intensities to the nearest 8-bit level.
    return {8'((int'(value[7:5])*255 + 3)/7),
            8'((int'(value[4:2])*255 + 3)/7), 8'(int'(value[1:0])*85)};
  endfunction

  // Lock on the first asserted DE after the startup prefill. Never resync
  // between frames: lost lines, extra pixels and frame-length drift must fail.
  initial begin : monitor
    logic [23:0] expected;
    frame = -1;
    @(posedge rst_n);
    do begin
      @(posedge pclk);
      #1;
      if (underflow === 1'b1) $fatal(1, "%0dp startup underflow", H);
    end while (de !== 1'b1);
    frame = 0;
    while (!done_o) begin
      for (int y = 0; y < VT; y++) begin
        for (int x = 0; x < HT; x++) begin
          if (underflow !== 1'b0) $fatal(1, "%0dp underflow at %0d,%0d", H,x,y);
          if (de !== (x < W && y < H) || hs !== (x >= HS_START && x < HS_END) ||
              vs !== (y >= VS_START && y < VS_END))
            $fatal(1, "%0dp timing at %0d,%0d DE=%b HS=%b VS=%b", H,x,y,de,hs,vs);
          if (x < BORDER || x >= W-BORDER || y >= H) begin
            if (rgb !== 24'd0) $fatal(1, "%0dp nonblack border at %0d,%0d", H,x,y);
          end else if (frame == target && (plane == TEXT || plane == PIXELS)) begin
            if (plane == TEXT)
              expected = text_color((x-BORDER)*640/(W-2*BORDER), y*480/H);
            else expected = expand(pattern((x-BORDER)/SCALE,y/SCALE));
            if (rgb !== expected)
              $fatal(1, "%0dp plane=%0d at %0d,%0d RGB=%h expected %h", H,plane,x,y,rgb,expected);
          end
          if (frame == target && plane == REPLAY && de)
            $fwrite(dst,"%c%c%c",rgb[23:16],rgb[15:8],rgb[7:0]);
          @(posedge pclk);
          #1;
        end
      end
      frame++;
    end
  end

  task automatic picture(input plane_e kind);
    // Let at least one entire frame pass after the last CPU write.
    target = frame + 2;
    plane = kind;
    wait (frame > target);
    plane = WARMUP;
  endtask
  task automatic write_port(input logic [15:0] addr, input logic [7:0] value);
    @(negedge clk);
    wr = 1'b1;
    port_addr = addr;
    data = value;
    @(negedge clk);
    wr = 1'b0;
  endtask
  task automatic check_port(input logic [15:0] addr, input logic [7:0] value);
    port_addr = addr;
    #1;
    if (status !== value)
      $fatal(1, "%0dp port %h got %h expected %h", H,addr,status,value);
  endtask
  task automatic wait_sample;
    port_addr = 16'h03D8;
    #1;
    if (status[3] !== 1'b0) $fatal(1, "%0dp sample stale after write", H);
    for (int n = 0; n < 7000 && !status[3]; n++) @(negedge clk);
    if (status[3:2] !== 2'b10) $fatal(1, "%0dp no fresh sample", H);
  endtask
  task automatic check_cell(input int col, row);
    write_port(16'h03D3,8'(col));
    write_port(16'h03D4,8'(row));
    wait_sample();
    check_port(16'h03D9,character(col,row));
    check_port(16'h03DA,attribute(col,row));
  endtask
  task automatic check_pixel(input int x, y);
    write_port(16'h03D6,8'(160*y+x));
    write_port(16'h03D7,8'((160*y+x)/256));
    wait_sample();
    check_port(16'h03DB,pattern(x,y));
  endtask
  task automatic start_text;
    write_port(16'h03D0,8'd4);
    check_port(16'h03D8,8'd7);
    wait_sample();
    write_port(16'h03D0,8'd6);
  endtask

  task automatic replay;
    int src, size;
    logic [7:0] ch, attr;
    src = $fopen("snapshot.hex","r");
    if (src != 0) begin
      if ($fscanf(src,"%d",size) != 1) $fatal(1, "Missing snapshot size");
      if (size == 4800) begin
        start_text();
        for (int y = 0; y < 30; y++) begin
          write_port(16'h03D3,0);
          write_port(16'h03D4,8'(y));
          for (int x = 0; x < 80; x++) begin
            if ($fscanf(src,"%h %h",ch,attr) != 2 || ch < 32 || ch > 126)
              $fatal(1, "Invalid text snapshot at %0d,%0d", x,y);
            write_port(16'h03D5,attr);
            write_port(16'h03D2,ch);
          end
        end
      end else if (size == 19200) begin
        write_port(16'h03D0,8'd2);
        repeat (19200) begin
          if ($fscanf(src,"%h",ch) != 1) $fatal(1, "Missing pixel data");
          write_port(16'h03D1,ch);
        end
        write_port(16'h03D0,8'd1);
      end else $fatal(1, "Invalid snapshot size");
      $fclose(src);
      dst = $fopen($sformatf("scanout-%0dp.ppm",H),"wb");
      if (dst == 0) $fatal(1, "Cannot write %0dp replay", H);
      $fwrite(dst,"P6\n%0d %0d\n255\n",W,H);
      picture(REPLAY);
      $fclose(dst);
    end
  endtask

  initial begin : driver
    rst_n = 1'b0;
    done_o = 1'b0;
    wr = 1'b0;
    port_addr = '0;
    data = '0;
    plane = WARMUP;
    target = -1;
    repeat (8) @(negedge clk);
    rst_n = 1'b1;
    repeat (3) @(negedge clk);
    check_port(16'h03D0,8'hB0);
    check_port(16'h03D2,8'hC2);
    start_text();
    for (int y = 0; y < 30; y++) begin
      write_port(16'h03D3,0);
      write_port(16'h03D4,8'(y));
      for (int x = 0; x < 80; x++) begin
        write_port(16'h03D5,attribute(x,y));
        write_port(16'h03D2,character(x,y));
      end
    end
    check_cell(0,0);
    check_cell(79,29);
    picture(TEXT);
    write_port(16'h03D0,8'd2);
    for (int i = 0; i < 19199; i++) write_port(16'h03D1,pattern(i%160,i/160));
    write_port(16'h03D0,8'd1);
    check_port(16'h03D0,8'hB0);
    write_port(16'h03D1,pattern(159,119));
    check_port(16'h03D0,8'hB2);
    check_port(16'h03D6,0);
    check_port(16'h03D7,0);
    write_port(16'h03D0,8'd1);
    check_port(16'h03D0,8'hB3);
    check_pixel(0,0);
    check_pixel(159,119);
    picture(PIXELS);
    write_port(16'h03D0,8'd0);
    check_port(16'h03D0,8'hB2);
    check_cell(43,21);
    picture(TEXT);
    replay();
    $display("ok %0dp %0dx%0d total: text, RGB332, text and C2 readback", H,HT,VT);
    done_o = 1'b1;
  end
endmodule : hd_case
