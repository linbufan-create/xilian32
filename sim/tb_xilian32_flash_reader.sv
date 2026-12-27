// scripts/run_flash_reader.ps1. Decode wire traffic as a mode-0 SPI NOR.
// Check ID, clock pauses, command filtering and the final address. FLASH READER PASS.
module tb_xilian32_flash_reader;
  logic legacy_done, desktop_done;
  reader_case legacy (.done_o(legacy_done));
  reader_case #(.DESKTOP_SLOT(1'b1)) desktop (.done_o(desktop_done));
  initial begin
    wait (legacy_done && desktop_done);
    $display("FLASH READER PASS: ID, 256 KiB, 128 KiB desktop, invalid commands, abort and reset");
    $finish;
  end
endmodule : tb_xilian32_flash_reader

module reader_case #(parameter bit DESKTOP_SLOT = 1'b0) (output logic done_o);
  logic clk, rst_n, cs, we, port_sel, miso, sck, mosi, ss_n;
  logic [7:0] din, dout;
  logic [31:0] command;
  int edges;
  xilian32_flash_reader #(.DESKTOP_SLOT(DESKTOP_SLOT)) dut (
    .clk_i(clk), .rst_ni(rst_n), .cs_i(cs), .we_i(we), .data_port_i(port_sel),
    .wdata_i(din), .rdata_o(dout), .flash_miso_i(miso), .flash_clk_o(sck),
    .flash_mosi_o(mosi), .flash_cs_no(ss_n)
  );

  task automatic step;
    logic old_sck;
    old_sck = sck;
    #5 clk = 1;
    #5 clk = 0;
    if (ss_n) begin
      if (sck !== 0) $fatal(1,"Clock active with CS high");
      edges = 0;
      command = 0;
    end else if (!old_sck && sck) begin
      if (edges < 32) command = {command[30:0],mosi};
      edges++;
    end
  endtask

  task automatic send_cmd(input logic [7:0] cmd);
    cs = 1;
    we = 1;
    port_sel = 0;
    din = cmd;
    step();
    cs = 0;
    we = 0;
    #1;
  endtask

  task automatic get_byte(input logic [7:0] value);
    int before_edges;
    before_edges = edges;
    for (int i = 7; i >= 0; i--) begin
      miso = value[i];
      repeat (4) step();
    end
    if (edges != before_edges + 8 || dout !== 8'ha3) $fatal(1,"Byte alignment");
    port_sel = 1;
    #1;
    if (dout !== value) $fatal(1,"Data %h != %h",dout,value);
    repeat (2) step();
    if (sck || edges != before_edges + 8) $fatal(1,"Unsolicited clocks");
    cs = 1;
    step();
    cs = 0;
    port_sel = 0;
    #1;
  endtask

  initial begin
    done_o = 0;
    clk = 0;
    rst_n = 0;
    cs = 0;
    we = 0;
    miso = 0;
    port_sel = 0;
    din = 0;
    step();
    rst_n = 1;
    for (int i = DESKTOP_SLOT ? 4 : 3; i < 256; i++) begin
      send_cmd(i[7:0]);
      if (!ss_n || dout !== 8'ha0) $fatal(1,"Accepted unknown command");
    end
    send_cmd(1);
    repeat (32) step();
    if (command !== 32'h9f) $fatal(1,"JEDEC command");
    get_byte(8'h0b);
    get_byte(8'h40);
    get_byte(8'h17);
    if (!ss_n || dout !== 8'ha0) $fatal(1,"JEDEC did not stop");
    send_cmd(2);
    repeat (11) step();
    send_cmd(0);
    if (!ss_n || sck) $fatal(1,"Abort");
    if (DESKTOP_SLOT) begin
      send_cmd(3);
      repeat (128) step();
      if (command !== 32'h0344_0000) $fatal(1,"Desktop address %h",command);
      for (int i = 0; i < 131072; i++) begin
        get_byte(8'hC4 ^ i[7:0] ^ i[15:8] ^ {7'd0,i[16]});
        if (ss_n !== (i == 131071)) $fatal(1,"Desktop boundary %d",i);
      end
      if (dout !== 8'hA0 || sck) $fatal(1,"Desktop did not stop");
      send_cmd(3);
      repeat (160) step();
      if (dout !== 8'hA3) $fatal(1,"Desktop restart");
      send_cmd(0);
      if (!ss_n || sck || dout !== 8'hA0) $fatal(1,"Desktop abort");
    end
    send_cmd(2);
    repeat (128) step();
    if (command !== 32'h0340_0000) $fatal(1,"Read address %h",command);
    for (int i = 0; i < 262144; i++) begin
      get_byte(i[7:0] ^ i[15:8] ^ {6'd0,i[17:16]});
      if (ss_n !== (i == 262143)) $fatal(1,"Slot boundary %d",i);
    end
    send_cmd(2);
    repeat (6) step();
    rst_n = 0;
    step();
    if (!ss_n || sck || dout !== 8'ha0) $fatal(1,"Reset");
    done_o = 1;
  end
endmodule : reader_case
