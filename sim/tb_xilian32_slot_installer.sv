// scripts/run_slot_installer.ps1. Check mode-0 pin traffic, not internal counters.
// Check each fixed write window independently and read back through the shared port.
module tb_xilian32_slot_installer;
  logic lower_done, upper_done, desktop_done, conflict_done;
  installer_case #(.UPPER_ONLY(1'b0)) full (.done_o(lower_done));
  installer_case #(.UPPER_ONLY(1'b1)) upper (.done_o(upper_done));
  installer_case #(.DESKTOP_SLOT(1'b1)) desktop (.done_o(desktop_done));
  installer_case #(.UPPER_ONLY(1'b1), .DESKTOP_SLOT(1'b1)) conflict (.done_o(conflict_done));
  initial begin
    wait (lower_done && upper_done && desktop_done && conflict_done);
    $display("SLOT INSTALLER PASS");
    $finish;
  end
endmodule : tb_xilian32_slot_installer

module installer_case #(
  parameter bit UPPER_ONLY = 1'b0,
  parameter bit DESKTOP_SLOT = 1'b0
) (output logic done_o);
  localparam int START_PAGE = DESKTOP_SLOT ? 1024 : (UPPER_ONLY ? 512 : 0);
  localparam int END_PAGE = DESKTOP_SLOT ? (UPPER_ONLY ? 1024 : 1536) : 1024;
  localparam logic [7:0] SIGNATURE = UPPER_ONLY == DESKTOP_SLOT ? 8'hFF :
                                     DESKTOP_SLOT ? 8'hB4 : 8'hB1;
  logic clk, rst_n, cs, we, sel, miso, sck, mosi, ss_n;
  logic [7:0] din, dout;
  xilian32_slot_installer #(.UPPER_ONLY(UPPER_ONLY), .DESKTOP_SLOT(DESKTOP_SLOT)) dut (
    .clk_i(clk), .rst_ni(rst_n), .cs_i(cs), .we_i(we), .data_port_i(sel),
    .wdata_i(din), .rdata_o(dout), .flash_miso_i(miso), .flash_clk_o(sck),
    .flash_mosi_o(mosi), .flash_cs_no(ss_n)
  );

  task automatic step;
    #5 clk = 1;
    #5 clk = 0;
  endtask

  task automatic check_read(input logic [7:0] cmd, input logic [7:0] high_addr);
    send(0,cmd);
    expect_byte(8'h03,0);
    expect_byte(high_addr,0);
    expect_byte(0,0);
    expect_byte(0,0);
    expect_byte(0,8'h6A);
    if (ss_n || dout !== 8'hA3) $fatal(1,"No reader byte");
    // Installer commands must never preempt the shared reader.
    send(0,8'h12);
    send(0,8'h10);
    sel = 1;
    #1;
    if (ss_n || dout !== 8'h6A) $fatal(1,"Reader data masked or preempted");
    send(0,0);
    if (!ss_n || dout !== 8'hA0) $fatal(1,"Reader abort");
    sel = 1;
    #1;
    if (dout !== SIGNATURE) $fatal(1,"Installer ID after read");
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
    for (int op = DESKTOP_SLOT ? 4 : 3; op < 256; op++) begin
      if (op < 16 || op > 18) begin
        send(0,op[7:0]);
        if (!ss_n) $fatal(1,"Unexpected command");
      end
    end
    sel = 1;
    #1;
    if (dout !== SIGNATURE) $fatal(1,"Installer ID");
    check_read(2,8'h40);
    if (DESKTOP_SLOT) check_read(3,8'h44);
    for (int p = START_PAGE; p < END_PAGE; p++) begin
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
      expect_byte(8'h40 + {5'd0,p[10:8]},0);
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
    if (DESKTOP_SLOT) check_read(3,8'h44);
    send(0,16);
    if (!ss_n) $fatal(1,"WREN re-enabled by a read");
    send(0,18);
    if (!ss_n) $fatal(1,"Page wrap after read");
    $display("ok upper=%b desktop=%b program pages %0d",UPPER_ONLY,DESKTOP_SLOT,END_PAGE-START_PAGE);
    done_o = 1;
  end
endmodule : installer_case
