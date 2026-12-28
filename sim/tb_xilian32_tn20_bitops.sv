// XL33 register bit tests. Direct IA-32 bytes and a random-access bit oracle
// are independent of the DUT's serial rotation. scripts/run_tn20_bitops.ps1
// checks the final TN20 BITOPS TEST PASS marker for both parameter settings.
module tb_xilian32_tn20_bitops;
  logic clk, on_done, off_done;
  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  tn20_bitops_cases #(.ENABLED(1'b1)) u_on (.clk_i(clk), .finished_o(on_done));
  tn20_bitops_cases #(.ENABLED(1'b0)) u_off (.clk_i(clk), .finished_o(off_done));

  initial begin
    wait (on_done && off_done);
    $display("TN20 BITOPS TEST PASS enabled=1104 disabled=16");
    $finish;
  end
endmodule : tb_xilian32_tn20_bitops

module tn20_bitops_cases #(
  parameter bit ENABLED = 1'b0
) (
  input  logic clk_i,
  output logic finished_o
);
  // mov esp,800000h / jmp 8:2000h or 0:2000h. The last group uses 16-bit
  // defaults, including a 66h override to request a 32-bit operand there.
  localparam logic [127:0] ROM32 = 128'hF4F4_F4F4_F400_0820_00EA_0080_0000_BC66;
  localparam logic [127:0] ROM16 = 128'hF4F4_F4F4_F400_0020_00EA_0080_0000_BC66;
  localparam int ALIAS = 1024, LOCK_REG = 1040, MEM = 1056, LOCK_MEM = 1072, LEGACY = 1088;
  logic rst_n, legacy, fetch, halt, fault, cs, we, req, wr, done;
  logic [31:0] addr, eax;
  logic [15:0] ip, port_addr;
  logic [7:0] port_data, wdata;
  logic [22:0] ram_addr, next_q;
  logic [7:0] code [0:63];
  logic [1:0] phase_q;
  logic waiting_q;
  int size, stalls, checks;

  xilian32_compact #(
    .EXTERNAL_RAM(1'b1), .UNIFIED(1'b1), .REG_BITOPS(ENABLED)
  ) dut (
    .clk_i(clk_i), .rst_ni(rst_n), .fetch_o(fetch), .addr_o(addr),
    .ready_i(1'b1), .valid_i(fetch), .line_i(legacy ? ROM16 : ROM32), .err_i(1'b0),
    .io_cs_o(cs), .io_we_o(we), .io_port_o(port_addr), .io_data_o(port_data),
    .io_data_i(8'hFF), .halted_o(halt), .fault_o(fault), .ip_o(ip), .eax_o(eax),
    .mem_req_o(req), .mem_we_o(wr), .mem_addr_o(ram_addr), .mem_wdata_o(wdata),
    .mem_done_i(done), .mem_rdata_i(code[ram_addr[5:0]])
  );

  // Every guest is straight-line code. Even a speculative operand read
  // from the otherwise valid RAM address 1234h must fail the test.
  assign done = req && (phase_q == 2'd3);
  always_ff @(posedge clk_i or negedge rst_n) begin
    if (!rst_n) begin
      next_q <= 23'h00_2000;
      phase_q <= 2'd0;
      waiting_q <= 1'b0;
      stalls <= 0;
    end else begin
      phase_q <= phase_q + 2'd1;
      waiting_q <= req && !done;
      if (fetch && addr !== 32'hFFFF_FFF0) $fatal(1, "FAIL ROM address %h", addr);
      if (cs) $fatal(1, "FAIL unexpected IO %b %h %h", we, port_addr, port_data);
      if (waiting_q && !req) $fatal(1, "FAIL dropped RAM request at IP=%h", ip);
      if (req && (wr || ram_addr !== next_q || ram_addr >= 23'h00_2040))
        $fatal(1, "FAIL RAM wr=%b addr=%h expected=%h data=%h IP=%h", wr, ram_addr, next_q, wdata, ip);
      if (req && !done) stalls <= stalls + 1;
      if (done) next_q <= next_q + 23'd1;
    end
  end

  task automatic emit(input logic [7:0] value);
    code[size] = value;
    size++;
  endtask

  task automatic mov32(input logic [7:0] opcode, input logic [31:0] value);
    if (legacy) emit(8'h66);
    emit(opcode);
    for (int i = 0; i < 4; i++) emit(value[i*8 +: 8]);
  endtask

  task automatic check_guest(input int id);
    logic [1:0] op;
    logic [2:0] dst, src;
    logic word16, same, imm, mem, locked, reject, old_bit, sampled;
    logic [31:0] operand, offset, seed;
    logic [4:0] index, other_flags;
    logic [15:0] trigger_ip, stop_ip;
    logic [255:0] expected;
    int cycles, writes;
    begin
      rst_n = 1'b0;
      legacy = id >= LEGACY;
      same = (id >= ALIAS) && (id < LOCK_REG);
      locked = ((id >= LOCK_REG) && (id < MEM)) || ((id >= LOCK_MEM) && !legacy);
      mem = (id >= MEM) && !legacy;
      reject = !ENABLED || legacy || locked || mem;
      op = id[1:0];
      word16 = id[2];
      imm = id[3] && !same;
      // Exercise all eight registers, including ESP. Leave EAX as a valid
      // address in memory controls and use ECX,EBX in the first group.
      dst = (id < ALIAS) ? (id[9:7] ^ 3'd1) : 3'd1;
      src = dst ^ 3'd2;
      operand = id[4] ? 32'h5AA5_3C3C : 32'hA55A_C3C3;
      if (same) operand = id[3] ? 32'h8000_800F : 32'hA400_0004;
      offset = {27'h7FF_FFFF, id[9:5]};
      index = same ? operand[4:0] : offset[4:0];
      if (word16) index[4] = 1'b0;
      old_bit = operand[index];

      // Independently derived PF, AF, ZF, SF, OF after adding one to EAX.
      case (id[6:5])
        2'd0: begin
          seed = 32'h7FFF_FFFF;
          other_flags = 5'b11011;
        end
        2'd1: begin
          seed = 32'hFFFF_FFFF;
          other_flags = 5'b11100;
        end
        2'd2: begin
          seed = 32'h0000_0000;
          other_flags = 5'b00000;
        end
        default: begin
          seed = 32'h0000_0002;
          other_flags = 5'b10000;
        end
      endcase
      size = 0;
      mov32(8'hB8, seed);
      if (legacy) emit(8'h66);
      emit(8'h83);
      emit(8'hC0);
      emit(8'h01);
      mov32(8'hB8, 32'h0000_1234);
      mov32({5'b10111, dst}, operand);
      mov32({5'b10111, src}, offset);
      emit(old_bit ? 8'hF8 : 8'hF9); // CF starts opposite the selected bit.
      trigger_ip = 16'h2000 + size[15:0];
      if (locked) emit(8'hF0);
      if (word16 != legacy) emit(8'h66);
      emit(8'h0F);
      // 0F AB D9 is the BTS ECX,EBX emitted in the i386 poll guest.
      emit(imm ? 8'hBA : {3'b101, op, 3'b011});
      emit({mem ? 2'b00 : 2'b11, imm ? {1'b1, op} : (same ? dst : src), mem ? 3'd0 : dst});
      if (imm) emit(offset[7:0]);
      if ((id == 1) && ({code[size-3], code[size-2], code[size-1]} !== 24'h0F_AB_D9))
        $fatal(1, "FAIL missing poll guest encoding");
      stop_ip = reject ? trigger_ip : (16'h2000 + size[15:0]);
      emit(8'hF4);

      expected = '0;
      expected[31:0] = 32'h0000_1234;
      expected[159:128] = 32'h0080_0000;
      expected[dst*32 +: 32] = operand;
      expected[src*32 +: 32] = offset;
      cycles = 0;
      writes = 0;
      sampled = 1'b0;
      @(negedge clk_i);
      rst_n = 1'b1;
      do begin
        @(negedge clk_i);
        cycles++;
        if (req && ram_addr == {7'd0, trigger_ip}) begin
          sampled = 1'b1;
          if (dut.gprs !== expected || dut.flags_q !== {!old_bit, other_flags})
            $fatal(1, "FAIL setup id=%0d flags=%b GPR=%h", id, dut.flags_q, dut.gprs);
        end
        if (ip == trigger_ip && dut.u_regs.we_i) writes++;
      end while (!halt && !fault && cycles < 600);

      if (!reject) begin
        case (op)
          2'd1: operand[index] = 1'b1;
          2'd2: operand[index] = 1'b0;
          2'd3: operand[index] = !old_bit;
          default: begin end
        endcase
        expected[dst*32 +: 32] = operand;
      end
      if (!sampled || (stalls == 0) || ip !== stop_ip || halt !== !reject || fault !== reject ||
          req || waiting_q || eax !== expected[31:0] || dut.gprs !== expected ||
          dut.flags_q !== {reject ? !old_bit : old_bit, other_flags} ||
          writes != ((reject || op == 2'd0) ? 0 : 1))
        $fatal(1, "FAIL en=%b id=%0d IP=%h halt=%b fault=%b r%0d=%h/%h flags=%b writes=%0d",
               ENABLED, id, ip, halt, fault, dst, dut.gprs[dst*32 +: 32], operand,
               dut.flags_q, writes);
      checks++;
    end
  endtask

  initial begin
    finished_o = 1'b0;
    checks = 0;
    for (int i = 0; i < (ENABLED ? 1104 : 16); i++) check_guest(i);
    rst_n = 1'b0;
    $display("ok REG_BITOPS=%b checks=%0d", ENABLED, checks);
    finished_o = 1'b1;
  end
endmodule : tn20_bitops_cases
