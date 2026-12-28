// XL33 compact GS: independent byte-level checks and fixed fault addresses.
// scripts/run_tn20_gs.ps1 assembles examples/tn20/gs.asm. TN20 GS TEST PASS.
module tb_xilian32_tn20_gs;
  // 16-bit reset vector: mov esp,800000h / jmp 8:2000h.
  localparam logic [127:0] ROM = 128'hF4F4_F4F4_F400_0820_00EA_0080_0000_BC66;
  logic clk, rst_n, fetch, halt, fault, cs, we, req, wr, done;
  logic [31:0] addr, eax;
  logic [15:0] ip, port_addr;
  logic [7:0] port_data, wdata, rdata;
  logic [22:0] ram_addr;
  logic [3:0] guest;
  logic [7:0] images [0:3071];
  logic [7:0] data [0:63];
  logic [1:0] phase;
  logic waiting;
  logic [31:0] held;
  int writes, stalls, checks;
  logic [2:0] wrap_reads;

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  xilian32_compact #(
    .EXTERNAL_RAM(1'b1), .UNIFIED(1'b1), .GS_TLS(1'b1)
  ) dut (
    .clk_i(clk), .rst_ni(rst_n), .fetch_o(fetch), .addr_o(addr),
    .ready_i(1'b1), .valid_i(fetch), .line_i(ROM), .err_i(1'b0),
    .io_cs_o(cs), .io_we_o(we), .io_port_o(port_addr), .io_data_o(port_data),
    .io_data_i(8'hFF), .halted_o(halt), .fault_o(fault), .ip_o(ip), .eax_o(eax),
    .mem_req_o(req), .mem_we_o(wr), .mem_addr_o(ram_addr), .mem_wdata_o(wdata),
    .mem_done_i(done), .mem_rdata_i(rdata)
  );

  // Sparse RAM: one code page per guest, two TLS records and the stack top.
  // All other addresses are forbidden, even before the first byte completes.
  logic code_page, tls_page, stack_top;
  logic [5:0] index;
  assign code_page = ram_addr[22:8] == 15'h0020;
  assign tls_page = ram_addr[22:5] == 18'h0_91A0;
  assign stack_top = ram_addr >= 23'h7F_FFFC;
  assign index = stack_top ? {4'hF, ram_addr[1:0]} : {1'b0, ram_addr[4:0]};
  assign done = req && (phase == 2'd3);
  assign rdata = code_page ? images[{guest, ram_addr[7:0]}] : data[index];

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      phase <= 2'd0;
      waiting <= 1'b0;
      held <= 32'd0;
      writes <= 0;
      wrap_reads <= 3'd0;
      stalls <= 0;
      for (int i = 0; i < 64; i++) data[i] <= 8'hA5;
    end else begin
      phase <= phase + 2'd1;
      if (fetch && (addr !== 32'hFFFF_FFF0))
        $fatal(1, "FAIL guest=%0d unexpected ROM fetch %h", guest, addr);
      if (cs) $fatal(1, "FAIL guest=%0d external IO %b %h %h", guest, we, port_addr, port_data);
      if (waiting && (!req || ({wr, ram_addr, wdata} !== held)))
        $fatal(1, "FAIL guest=%0d unstable memory request at IP=%h", guest, ip);
      waiting <= req && !done;
      held <= {wr, ram_addr, wdata};
      if (req && !done) stalls <= stalls + 1;
      if (req && !(code_page && !wr) && !((guest == 4'd0) && (tls_page || stack_top))) begin
        // Guest 11 uses a 67h override to read the second record exactly once.
        if ((guest != 4'd11) || wr || (wrap_reads >= 3'd4) ||
            (ram_addr !== (23'h12_3411 + {20'd0, wrap_reads})))
          $fatal(1, "FAIL guest=%0d unexpected RAM wr=%b addr=%h IP=%h", guest, wr, ram_addr, ip);
        if (done) wrap_reads <= wrap_reads + 3'd1;
      end
      if (done && wr) begin
        data[index] <= wdata;
        writes <= writes + 1;
      end
    end
  end

  // Little-endian dwords at 123401h, 123411h and 7FFFFCh, plus one
  // 16-bit selector at 123418h. All guards must retain their reset fill.
  function automatic logic [7:0] expected_byte(input int offset);
    case (offset)
      1: return 8'h44;
      2: return 8'h33;
      3: return 8'h22;
      4: return 8'h11;
      17, 60: return 8'h88;
      18, 61: return 8'h77;
      19, 62: return 8'h66;
      20, 63: return 8'h55;
      24: return 8'h33;
      25: return 8'h00;
      default: return 8'hA5;
    endcase
  endfunction

  task automatic check_guest(input logic [3:0] number, input logic expect_fault);
    int cycles;
    begin
      guest = number;
      cycles = 0;
      // S_HALT and S_FAULT last one cycle before returning to the ROM.
      do begin
        @(negedge clk);
        cycles++;
      end while (!fault && !halt && (cycles < 10000));
      if ((fault !== expect_fault) || (halt !== !expect_fault) || (ip !== 16'h20F0) ||
          (!expect_fault && (eax !== 32'h4753_544C)) || req || waiting)
        $fatal(1, "FAIL guest=%0d fault=%b/%b halt=%b IP=%h EAX=%h cycles=%0d",
               guest, fault, expect_fault, halt, ip, eax, cycles);
      if (writes != 14 || stalls == 0)
        $fatal(1, "FAIL guest=%0d writes=%0d stalls=%0d", guest, writes, stalls);
      for (int i = 0; i < 64; i++) begin
        if (data[i] !== expected_byte(i))
          $fatal(1, "FAIL guest=%0d byte=%0d actual=%h expected=%h",
                 guest, i, data[i], expected_byte(i));
      end
      checks++;
      $display("ok guest=%0d fault=%b IP=%h cycles=%0d", guest, fault, ip, cycles);
    end
  endtask

  initial begin
    $readmemh("gs.hex", images);
    rst_n = 1'b0;
    guest = 4'd0;
    checks = 0;
    repeat (3) @(negedge clk);
    rst_n = 1'b1;
    check_guest(4'd0, 1'b0);
    for (int i = 1; i <= 10; i++) check_guest(i[3:0], 1'b1);
    check_guest(4'd11, 1'b0);
    if (wrap_reads !== 3'd4) $fatal(1, "FAIL 67h GS byte count=%0d", wrap_reads);
    $display("TN20 GS TEST PASS checks=%0d", checks);
    $finish;
  end
endmodule : tb_xilian32_tn20_gs
