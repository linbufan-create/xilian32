`timescale 1ns/1ps
// Verifier-authored unit harness for the isolated, unmodified xianli32_uart16550.
// Drives only the public register bus. Internal tick/tx state are read for logging.
module uart_timing_sweep_tb;
  localparam int HALF_NS = 5;
  logic clk = 1'b0;
  always #HALF_NS clk = ~clk;
  logic rst_ni, cs_i, we_i;
  logic [2:0] addr_i;
  logic [7:0] wdata_i, rdata_o;
  logic rxd_i, txd_o, irq_o;
  xianli32_uart16550 dut(
    .clk_i(clk), .rst_ni(rst_ni), .cs_i(cs_i), .we_i(we_i),
    .addr_i(addr_i), .wdata_i(wdata_i), .rdata_o(rdata_o),
    .txd_o(txd_o), .rxd_i(rxd_i), .irq_o(irq_o));

  integer trial_id = -1;
  integer cur_d = 0;
  integer cur_phase = 0;
  bit capture = 1'b0;
  integer edge_count = 0;
  always @(txd_o) begin
    if (capture) begin
      $display("EDGE,%0d,%0d,%0d,%0d,%0d,%0d", trial_id, cur_d, cur_phase,
               $time, dut.tick_cnt, txd_o);
      edge_count = edge_count + 1;
    end
  end

  task automatic bus_write(input [2:0] a, input [7:0] v);
    begin
      @(negedge clk); cs_i = 1'b1; we_i = 1'b1; addr_i = a; wdata_i = v;
      @(posedge clk);
      @(negedge clk); cs_i = 1'b0; we_i = 1'b0; addr_i = 3'd0; wdata_i = 8'h00;
    end
  endtask

  task automatic do_reset;
    begin
      @(negedge clk); rst_ni = 1'b0; cs_i = 1'b0; we_i = 1'b0;
      addr_i = 3'd0; wdata_i = 8'h00; rxd_i = 1'b1;
      repeat (3) @(posedge clk);
      @(negedge clk); rst_ni = 1'b1;
    end
  endtask

  task automatic config_d(input integer d_in);
    logic [15:0] dv;
    begin
      dv = d_in[15:0];
      bus_write(3'd3, 8'h83);       // DLAB=1, 8N1
      bus_write(3'd0, dv[7:0]);    // DLL
      bus_write(3'd1, dv[15:8]);   // DLM
      bus_write(3'd3, 8'h03);      // DLAB=0, 8N1
      bus_write(3'd2, 8'h01);      // FIFO enable for queued second byte
    end
  endtask

  task automatic finish_trial(input integer trial, input integer d_in,
                              input integer phase_in, input integer period_in);
    integer guard, maxwait;
    begin
      maxwait = 340 * period_in + 2000;
      guard = 0;
      while ((dut.tx_state !== 1'b0 || dut.tx_count !== 5'd0) && guard < maxwait) begin
        @(posedge clk); guard = guard + 1;
      end
      if (guard >= maxwait) $display("TIMEOUT,%0d,%0d,%0d", trial, d_in, phase_in);
      repeat (3) @(posedge clk);
      capture = 1'b0;
      $display("TRIAL_END,%0d,%0d,%0d,edges=%0d,guard=%0d", trial, d_in,
               phase_in, edge_count, guard);
      if (edge_count != 20) $display("EDGE_COUNT_BAD,%0d,%0d,%0d,%0d", trial, d_in,
                                     phase_in, edge_count);
    end
  endtask

  // Put the first THR write at a specific free-running tick_cnt value.
  task automatic write_thr_at(input [15:0] want_cnt);
    begin
      while (dut.tick_cnt != want_cnt) @(negedge clk);
      cs_i = 1'b1; we_i = 1'b1; addr_i = 3'd0; wdata_i = 8'h55;
      @(posedge clk);
      @(negedge clk); cs_i = 1'b0; we_i = 1'b0; addr_i = 3'd0; wdata_i = 8'h00;
    end
  endtask

  string mode;
  integer trial, d_in, delay_in, maxd, eff_period, idx, kind;
  integer large_d [0:11];
  initial begin
    rst_ni = 1'b0; cs_i = 1'b0; we_i = 1'b0; addr_i = 3'd0;
    wdata_i = 8'h00; rxd_i = 1'b1;
    large_d[0]=65; large_d[1]=68; large_d[2]=96; large_d[3]=127;
    large_d[4]=128; large_d[5]=255; large_d[6]=256; large_d[7]=1000;
    large_d[8]=4095; large_d[9]=4096; large_d[10]=65535; large_d[11]=0;
    if (!$value$plusargs("MODE=%s", mode)) mode = "small";
    trial = 0;
    if (mode == "small") begin
      if (!$value$plusargs("MAXD=%d", maxd)) maxd = 64;
      for (d_in = 1; d_in <= maxd; d_in = d_in + 1) begin
        // delay=0 and delay=1 both first drive on the next negedge. Start at 1
        // so delay=1..D cover D distinct launch residues without duplication.
        for (delay_in = 1; delay_in <= d_in; delay_in = delay_in + 1) begin
          trial_id = trial;
          do_reset();
          config_d(d_in);
          repeat (delay_in) @(posedge clk);
          cur_d = d_in; cur_phase = delay_in - 1; edge_count = 0; capture = 1'b1;
          bus_write(3'd0, 8'h55);
          bus_write(3'd0, 8'h55);
          finish_trial(trial, d_in, delay_in - 1, d_in);
          trial = trial + 1;
        end
      end
      $display("SWEEP_DONE,mode=small,maxd=%0d,trials=%0d", maxd, trial);
    end else begin
      for (idx = 0; idx < 12; idx = idx + 1) begin
        d_in = large_d[idx];
        eff_period = (d_in == 0) ? 65536 : d_in;
        // kind 0: push at D-3 -> launch two cycles later, next tick in 1 clock.
        // kind 1: push at D-2 -> launch on tick edge, next tick in D clocks.
        for (kind = 0; kind < 2; kind = kind + 1) begin
          trial_id = trial;
          do_reset();
          config_d(d_in);
          @(negedge clk);
          cur_d = d_in; cur_phase = kind; edge_count = 0; capture = 1'b1;
          if (kind == 0) write_thr_at(eff_period[15:0] - 16'd3);
          else           write_thr_at(eff_period[15:0] - 16'd2);
          bus_write(3'd0, 8'h55);
          finish_trial(trial, d_in, kind, eff_period);
          trial = trial + 1;
        end
      end
      $display("SWEEP_DONE,mode=large_extrema,trials=%0d", trial);
    end
    $finish;
  end
endmodule
