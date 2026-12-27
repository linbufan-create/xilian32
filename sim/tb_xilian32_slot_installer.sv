// scripts/run_slot_installer.ps1. Check mode-0 pin traffic, not internal counters.
// Expect only WREN, RDSR and aligned PP within [0x400000,0x440000).
module tb_xilian32_slot_installer;
  logic lower_done, upper_done;
  installer_case #(.UPPER_ONLY(1'b0)) full (.done_o(lower_done));
  installer_case #(.UPPER_ONLY(1'b1)) upper (.done_o(upper_done));
  initial begin
    wait (lower_done && upper_done);
    $display("SLOT INSTALLER PASS");
    $finish;
  end
endmodule : tb_xilian32_slot_installer

module installer_case #(parameter bit UPPER_ONLY = 1'b0) (output logic done_o);
  logic clk, rst_n, cs, we, sel, miso, sck, mosi, ss_n;
  logic [7:0] din, dout;
  xilian32_slot_installer #(.UPPER_ONLY(UPPER_ONLY)) dut (
    .clk_i(clk), .rst_ni(rst_n), .cs_i(cs), .we_i(we), .data_port_i(sel),
    .wdata_i(din), .rdata_o(dout), .flash_miso_i(miso), .flash_clk_o(sck),
    .flash_mosi_o(mosi), .flash_cs_no(ss_n)
  );

  task automatic step;
    #5 clk = 1;
    #5 clk = 0;
  endtask

  task automatic send(input logic port_sel, input logic [7:0] value);
    if (sck !== 0) $fatal(1,"SCK high");
    cs = 1;
    we = 1;
    sel = port_sel;
    din = value;
    step();
    cs = 0;
    we = 0;
    sel = 0;
    #1;
  endtask

  task automatic expect_byte(input logic [7:0] expected, input logic [7:0] response);
    for (int i = 7; i >= 0; i--) begin
      miso = response[i];
      repeat (2) step();
      if (ss_n !== 0 || sck !== 1 || mosi !== expected[i]) $fatal(1,"SPI mismatch");
      repeat (2) step();
      if (sck !== 0) $fatal(1,"SCK high");
    end
  endtask

  initial begin
    done_o = 0;
    clk = 0;
    cs = 0;
    sel = 0;
    din = 0;
    we = 0;
    rst_n = 0;
    miso = 0;
    step();
    rst_n = 1;
    step();
    for (int op = 3; op < 256; op++) begin
      if (op < 16 || op > 18) begin
        send(0,op[7:0]);
        if (!ss_n) $fatal(1,"Unexpected command");
      end
    end
    sel = 1;
    #1;
    if (dout !== (UPPER_ONLY ? 8'hB1 : 8'hFF)) $fatal(1,"Installer ID");
    for (int p = UPPER_ONLY ? 512 : 0; p < 1024; p++) begin
      send(0,16);
      expect_byte(6,0);
      if (!ss_n || dout !== 8'hA0) $fatal(1,"WREN");
      send(0,17);
      expect_byte(5,0);
      expect_byte(0,2);
      if (!ss_n || dout !== 8'hA3) $fatal(1,"RDSR");
      sel = 1;
      cs = 1;
      #1;
      if (dout !== 2) $fatal(1,"Status data");
      step();
      send(0,18);
      expect_byte(2,0);
      expect_byte(8'h40 + {6'd0,p[9:8]},0);
      expect_byte(p[7:0],0);
      expect_byte(0,0);
      for (int i = 0; i < 256; i++) begin
        if (ss_n || dout !== 8'hB3) $fatal(1,"Page %d byte %d",p,i);
        send(1,i[7:0]);
        expect_byte(i[7:0],0);
      end
      if (!ss_n || dout !== 8'hA0) $fatal(1,"Page end");
    end
    send(0,16);
    if (!ss_n) $fatal(1,"WREN beyond limit");
    send(0,18);
    if (!ss_n) $fatal(1,"Page wrap");
    done_o = 1;
  end
endmodule : installer_case
