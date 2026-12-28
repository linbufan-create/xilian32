// Pin-level COM1/COM2 test with the x86 guest in sim/tests/tn20_uart2.asm.
// Peer clocks follow 27 MHz / 115200 and the specified 16x latch divisors.
// scripts/run_tn20_uart2.ps1 expects TN20 UART2 TEST PASS.
module tb_xilian32_tn20_uart2;
  logic clk, reset, rx1, rx2, tx1, tx2, led_n;
  int errors;
  xilian32_tn20 dut (
    .clk_i(clk), .rst_i(reset), .uart_rxd_i(rx1), .uart_txd_o(tx1),
    .uart2_rxd_i(rx2), .uart2_txd_o(tx2), .led_no(led_n)
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end
  initial begin
    repeat (100000) @(negedge clk);
    $fatal(1, "FAIL timeout ip=%h", dut.u_system.ip);
  end
  always @(negedge clk) begin
    if (!reset && (dut.u_system.halted || dut.u_system.fault))
      $fatal(1, "FAIL UART guest ip=%h", dut.u_system.ip);
    if (!reset && dut.u_system.io_cs && dut.u_system.uart_sel && dut.u_system.uart2_sel)
      $fatal(1, "FAIL COM1 and COM2 selected together");
  end

  task automatic check_tx(input bit aux, input int clocks, input logic [7:0] value);
    logic [9:0] frame;
    begin
      while ((aux ? tx2 : tx1) !== 1'b0) @(negedge clk);
      repeat (clocks / 2) @(negedge clk);
      for (int i = 0; i < 10; i++) begin
        if (i != 0) repeat (clocks) @(negedge clk);
        frame[i] = aux ? tx2 : tx1;
      end
      if (frame !== {1'b1,value,1'b0}) begin
        errors++;
        $display("FAIL aux=%b expected=%h frame=%b", aux, value, frame);
      end
    end
  endtask

  task automatic send_rx(input bit aux, input logic [7:0] value);
    logic [9:0] frame;
    begin
      frame = {1'b1,value,1'b0};
      for (int i = 0; i < 10; i++) begin
        if (aux) rx2 = frame[i];
        else rx1 = frame[i];
        // Ideal 115200 peer, rounded to successive 27 MHz clock edges.
        repeat (aux ? (((i+1)*1875)/8 - (i*1875)/8) : 192) @(negedge clk);
      end
    end
  endtask

  initial begin
    errors = 0;
    reset = 1'b1;
    rx1 = 1'b1;
    rx2 = 1'b1;
    repeat (8) @(negedge clk);
    reset = 1'b0;
    @(negedge tx2);
    @(negedge clk);
    rx2 = 1'b0;
    repeat (300) @(negedge clk);
    reset = 1'b1;
    rx2 = 1'b1;
    repeat (5) @(negedge clk);
    if ({tx1,tx2} !== 2'b11) $fatal(1, "FAIL reset idle");
    reset = 1'b0;

    fork
      check_tx(1'b0, 192, 8'hA6);
      check_tx(1'b1, 234, 8'h55);
      begin
        // 0x55 toggles at every boundary. Ignore the initial tick phase.
        @(negedge tx2);
        @(posedge tx2);
        for (int i = 0; i < 8; i++) begin
          time last;
          last = $time;
          @(tx2);
          if ($time - last != 2400) $fatal(1, "FAIL COM2 bit length");
        end
      end
    join
    repeat (300) @(negedge clk);
    fork
      send_rx(1'b0, 8'h3C);
      begin
        send_rx(1'b1, "O");
        send_rx(1'b1, "K");
        send_rx(1'b1, 8'h0D);
        send_rx(1'b1, 8'h0A);
      end
      check_tx(1'b1, 48, 8'hC3);
      check_tx(1'b0, 192, 8'h96);
    join
    repeat (2500) @(negedge clk);
    if (errors != 0 || {led_n,tx1,tx2} !== 3'b011)
      $fatal(1, "FAIL errors=%0d led_n=%b tx=%b%b", errors, led_n, tx1, tx2);
    $display("TN20 UART2 TEST PASS");
    $finish;
  end
endmodule : tb_xilian32_tn20_uart2
