// Directed port and pin checks. Run scripts/run_tn20_sd_write.ps1.
module tb_xilian32_sd_write;
  logic clk, rst_n, wr;
  logic [2:0] addr;
  logic [7:0] data;
  logic [7:0] status, ro_status;
  logic sck, cs_n, mosi, ro_sck, ro_cs_n, ro_mosi;
  logic [47:0] packet;
  int clocks;
  initial clk = 1'b0;
  always #5 clk = ~clk;
  xilian32_sd_spi #(.ALLOW_WRITE(1'b1)) dut (
    .clk_i(clk), .rst_ni(rst_n), .wr_i(wr), .addr_i(addr), .data_i(data),
    .data_o(status), .sd_clk_o(sck), .sd_cs_no(cs_n), .sd_mosi_o(mosi), .sd_miso_i(1'b1));
  xilian32_sd_spi ro (
    .clk_i(clk), .rst_ni(rst_n), .wr_i(wr), .addr_i(addr), .data_i(data),
    .data_o(ro_status), .sd_clk_o(ro_sck), .sd_cs_no(ro_cs_n), .sd_mosi_o(ro_mosi), .sd_miso_i(1'b1));

  always @(posedge sck or negedge rst_n) begin
    if (!rst_n) begin
      packet <= '0;
      clocks <= 0;
    end else begin
      packet <= {packet[46:0], mosi};
      clocks <= clocks + 1;
    end
  end

  task automatic send(input logic [2:0] a, input logic [7:0] d);
    @(negedge clk);
    addr = a;
    data = d;
    wr = 1'b1;
    @(negedge clk);
    wr = 1'b0;
    addr = 3'd0;
    while (status[0]) @(negedge clk);
    if (status[7:1] != {6'b101001, cs_n}) $fatal(1, "status");
    if (!ro_cs_n || !ro_mosi || ro_sck || ro_status != 8'hA6) $fatal(1, "RO");
  endtask

  initial begin
    rst_n = 1'b0;
    wr = 1'b0;
    addr = '0;
    data = '0;

    repeat (3) @(negedge clk);
    rst_n = 1'b1;
    send(7, 8'hA5);
    send(0, 24);
    send(2, 8'h34);
    send(3, 8'h12);
    send(0, 24);
    send(6, 8'hFE);
    if (clocks != 0 || !cs_n) $fatal(1, "guard");
    send(7, 8'hA5);
    send(0, 24);
    if (clocks != 48 || cs_n || packet != 48'h5800_0012_34FF) $fatal(1, "frame");
    send(6, 8'hFC);
    if (clocks != 48) $fatal(1, "token");
    send(6, 8'hFE);
    for (int i = 0; i < 514; ++i) begin
      send(6, i[7:0]);
      if (packet[7:0] != i[7:0]) $fatal(1, "data");
    end
    send(6, 8'hAA);
    if (clocks != 48 + 515*8) $fatal(1, "length");
    send(0, 255);
    send(0, 24);
    if (!cs_n) $fatal(1, "rearm");
    $display("SD WRITE GUARD PASS");
    $finish;
  end
endmodule : tb_xilian32_sd_write
