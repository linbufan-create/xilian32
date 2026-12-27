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
    .line_start_i(1'b0), .line_i(8'd0),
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
    port_addr = 16'h3d0;
    #1;
  endtask
  task automatic expect_port(input logic [15:0] addr, input logic [7:0] value);
    port_addr = addr;
    #1;
    if (status !== value) $fatal(1, "Port %h got %h expected %h",addr,status,value);
    port_addr = 16'h3d0;
    #1;
  endtask
  task automatic wait_sample;
    port_addr = 16'h3d8;
    #1;
    for (int n = 0; n < 3300 && !status[3]; n++) step();
    if (status[3:2] !== 2'b10) $fatal(1, "No fresh sample");
  endtask
  task automatic check_cell(input logic [7:0] x, y, ch, attr);
    write_port(16'h3d3,x);
    write_port(16'h3d4,y);
    wait_sample();
    expect_port(16'h3d9,ch);
    expect_port(16'h3da,attr);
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
  // Optional offline replay of C2 RAM readback. Use only CPU-facing I/O.
  // Capture the visible 720x480 area after a frame boundary, cursor hidden.
  task automatic replay;
    int src, dst, size;
    logic [7:0] ch, attr;
    src = $fopen("snapshot.hex", "r");
    if (src != 0) begin
      if ($fscanf(src,"%d",size) != 1) $fatal(1, "Missing snapshot size");
      if (size == 4800) begin
        write_port(16'h3d0,4);
        repeat (2400) step();
        write_port(16'h3d0,6);
        for (int row = 0; row < 30; row++) begin
          write_port(16'h3d3,0);
          write_port(16'h3d4,row[7:0]);
          for (int col = 0; col < 80; col++) begin
            if ($fscanf(src,"%h %h",ch,attr) != 2 || ch < 32 || ch > 126)
              $fatal(1, "Invalid cell at %0d,%0d",col,row);
            write_port(16'h3d5,attr);
            write_port(16'h3d2,ch);
          end
        end
      end else if (size == 19200) begin
        write_port(16'h3d0,2);
        for (int i = 0; i < size; i++) begin
          if ($fscanf(src,"%h",ch) != 1) $fatal(1, "Missing pixel %0d",i);
          write_port(16'h3d1,ch);
        end
        write_port(16'h3d0,1);
      end else $fatal(1, "Unexpected size %0d",size);
      $fclose(src);
      dst = $fopen("scanout.ppm","wb");
      if (dst == 0) $fatal(1, "Cannot open scanout");
      $fwrite(dst,"P6\n720 480\n255\n");
      origin();
      repeat (858*480) begin
        step();
        if (de) $fwrite(dst,"%c%c%c",rgb[23:16],rgb[15:8],rgb[7:0]);
      end
      $fclose(dst);
      $display("Rendered %0d VRAM bytes",size);
    end
  endtask

  initial begin
    int rd;
    logic [7:0] word8, decoded;
    logic [9:0] expected;
    clk = 0;
    rst_n = 0;
    wr = 0;
    port_addr = 16'h3d0;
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
    expect_port(16'h3d2,8'hc2);
    write_port(16'h3d6,8'hff);
    write_port(16'h3d7,8'h4a);
    expect_port(16'h3d6,0);
    expect_port(16'h3d7,0);
    wait_sample();
    expect_port(16'h3db,0);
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
    write_port(16'h3d6,8'hff);
    write_port(16'h3d7,8'h4a);
    write_port(16'h3d1,8'hdc);
    expect_port(16'h3d6,0);
    expect_port(16'h3d7,0);
    write_port(16'h3d7,8'h4a);
    write_port(16'h3d6,0);
    write_port(16'h3d7,8'h4b);
    write_port(16'h3d7,8'h80);
    expect_port(16'h3d6,8'hff);
    expect_port(16'h3d7,8'h4a);
    wait_sample();
    expect_port(16'h3db,8'hdc);
    write_port(16'h3d0,4);
    expect_port(16'h3d8,7);
    write_port(16'h3d2,"X");
    repeat (2398) step();
    expect_port(16'h3d8,7);
    step();
    expect_port(16'h3d8,3);
    check_cell(0,0," ",7);
    check_cell(79,29," ",7);
    write_port(16'h3d3,80);
    write_port(16'h3d4,30);
    write_port(16'h3d2,"Z");
    expect_port(16'h3d3,79);
    expect_port(16'h3d4,29);
    check_cell(79,29,"Z",7);
    check_cell(0,0," ",7);
    write_port(16'h3d5,8'h49);
    write_port(16'h3d2,"A");
    write_port(16'h3f8,"X");
    write_port(16'h3f8,12);
    expect_port(16'h3d3,1);
    check_cell(1,0," ",7);
    check_cell(0,0,"A",8'h49);
    write_port(16'h3d0,6);
    origin();
    repeat (42) step();
    if (rgb !== 24'h4068CD) $fatal(1, "Direct background");
    step();
    if (rgb !== 24'hFF6978) $fatal(1, "Direct foreground");
    repeat (14*858) step();
    if (rgb !== 24'h4068CD) $fatal(1, "Hidden cursor");
    write_port(16'h3d0,7);
    origin();
    repeat (14*858+43) step();
    if (rgb !== 24'h42E8FF) $fatal(1, "Visible cursor");
    for (int i = 0; i < 34; i++) begin
      write_port(16'h3d0,8);
      repeat (80) step();
      check_cell(79,28,"Z",7);
      check_cell(79,29," ",8'h49);
      write_port(16'h3d5,7);
      write_port(16'h3d2,"Z");
      write_port(16'h3d5,8'h49);
    end
    write_port(16'h3d0,3);
    wait_sample();
    check_cell(79,29," ",8'h49);
    check_cell(0,0," ",8'h49);
    write_port(16'h3d0,5);
    write_port(16'h3f8,"A");
    check_a();
    replay();
    $display("VIDEO PASS: %0d frames, 4096 TMDS samples",frames);
    $finish;
  end
endmodule : tb_xilian32_video
