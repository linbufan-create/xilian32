// Area-oriented, non-overlapped Xilian-32 execution engine for Tang Nano 20K.
// Reset ROM, 16/32-bit defaults, flat data, 8 KiB scratch or 8 MiB SDRAM.
// The released decoder holds a packet until the next start pulse. One GPR
// write port serves every instruction. Flat XL33 IDTR, software INT and IRETD.
// Optional GS_TLS adds one flat TLS base and register XCHG for XL33.
// Optional REG_BITOPS adds register-only BT/BTS/BTR/BTC for flat XL33.
// No external interrupts, privilege change, paging or rollback.
// UNIFIED enables a flat RAM program (0=16, 8=32) after a ROM far jump. Application
// HLT and faults return to the ROM monitor. Other profiles halt permanently.
`ifndef XILIAN32_COMPACT_SV
`define XILIAN32_COMPACT_SV
module xilian32_compact
  import xilian32_pkg::*;
  import xilian32_dec_pkg::*;
#(
  parameter bit EXTERNAL_RAM = 1'b0,
  parameter bit UNIFIED = 1'b0,
  parameter bit GS_TLS = 1'b0,
  parameter bit REG_BITOPS = 1'b0
)
(
  input  logic         clk_i,
  input  logic         rst_ni,
  output logic         fetch_o,
  output logic [31:0]  addr_o,
  input  logic         ready_i,
  input  logic         valid_i,
  input  logic [127:0] line_i,
  input  logic         err_i,
  output logic         io_cs_o,
  output logic         io_we_o,
  output logic [15:0]  io_port_o,
  output logic [7:0]   io_data_o,
  input  logic [7:0]   io_data_i,
  output logic         mem_req_o,
  output logic         mem_we_o,
  output logic [22:0]  mem_addr_o,
  output logic [7:0]   mem_wdata_o,
  input  logic         mem_done_i,
  input  logic [7:0]   mem_rdata_i,
  output logic         halted_o,
  output logic         fault_o,
  output logic [15:0]  ip_o,
  output logic [31:0]  eax_o
);
  typedef enum logic [4:0] {
    S_CLEAR, S_START, S_FETCH, S_WAIT, S_ADDRESS, S_PREP, S_EXEC,
    S_LOAD, S_CAPTURE, S_STORE, S_STACK, S_ALU, S_SHIFT, S_MULDIV,
    S_WB, S_HALT, S_FAULT, S_TRAP, S_GS
  } state_e;
  state_e state_q;
  typedef enum logic [3:0] {
    T_IDT_LIMIT, T_IDT_BASE, T_GATE_LO, T_GATE_HI, T_PUSH_FLAGS, T_PUSH_CS, T_PUSH_IP,
    T_POP_IP, T_POP_CS, T_POP_FLAGS
  } trap_step_e;
  trap_step_e trap_step_q;
  logic trap_c;
  logic [31:0] saved_flags_c;
  // Before LIDT, expose only the legacy gate at 0x400 to each new guest.
  logic [31:0] idt_base_q;
  logic [15:0] idt_limit_q;
  logic        idt_loaded_q;
  logic [7:0]  vector_c;
  logic [31:0] gate_addr_c;
  logic        flat32_c;
  // Trusted XL33 only. The staging register prevents partial base updates.
  localparam logic [15:0] GS_SELECTOR = 16'h0033;
  logic [23:0] gs_stage_q;
  logic [22:0] gs_base_q;
  logic        gs_valid_q, gs_loaded_q, gs_io_c;
  logic        table_op_c;
  logic [15:0] start_ip_q;
  logic [31:0] target_c, sp_next_q, stack_base_c, stack_after_c;
  logic mode32_q, indirect_push_c, return_c;
  logic [31:0] ip_q;
  logic ram_code_q, ram_fetch_c, need_byte_c;
  logic [1:0] exit_status_q;
  logic [3:0] length_q;
  logic byte_req, byte_valid, decoded, dec_advance_c;
  xilian32_dec_t d;
  xilian32_alu_flags_t flags_q, alu_flags;
  xilian32_alu_op_e alu_op_c;
  xilian32_width_e src_width_c, wb_width_q;
  logic [31:0] raw_a, raw_b, raw_c, reg_c, rm_c, acc_c;
  logic [31:0] reg_q, rm_q, alu_a_c, alu_b_c, alu_res;
  logic [31:0] ea_c, address_q, count_c;
  logic [255:0] gprs;
  logic [31:0] eax, ecx, edx, esp;
  logic [2:0] wb_idx_q, second_idx_q, ra_c, rb_c, rc_c;
  logic [31:0] wb_data_q, second_data_q, merged_c;
  logic second_q, cond_c, take_loop_c, carry_c;
  logic [7:0] ram_q [0:8191];
  logic [7:0] ram_byte_q;
  logic [12:0] ram_addr_q;
  logic [1:0] byte_index_q, last_q;
  logic [31:0] data_q;
  localparam logic [31:0] DATA_LAST = EXTERNAL_RAM ? 32'h007F_FFFF : 32'h0000_1FFF;
  logic push_c, pop_c, stack_c, store_only_c;
  logic [31:0] stack_step_c, stack_addr_c;
  logic [31:0] shift_q, shifted_c, mask_c;
  logic [4:0] shift_left_q, shift_count_c;
  logic shift_cf_q, shift_cf_c, msb_c, shift_msb_c;
  logic bit_op_c, bit_hit_c;
  logic [4:0] bit_index_c;
  logic [1:0] md_op_c;
  logic md_busy, md_done, md_ovf, md_err, md_start_c, md_multi_c;
  logic [31:0] md_lo, md_hi, md_upper_c, md_a_c, md_b_c;
  logic unused_c;

  function automatic logic [2:0] reg_num_f(input logic [2:0] n, input xilian32_width_e w);
    return (w == WIDTH_8) ? {1'b0, n[1:0]} : n;
  endfunction

  function automatic logic [31:0] narrow_f(input logic [31:0] v, input logic high_byte,
                                           input xilian32_width_e w);
    case (w)
      WIDTH_8: return {24'd0, high_byte ? v[15:8] : v[7:0]};
      WIDTH_16: return {16'd0, v[15:0]};
      default: return v;
    endcase
  endfunction

  function automatic logic [1:0] last_byte_f(input xilian32_width_e w);
    case (w)
      WIDTH_8: return 2'd0;
      WIDTH_16: return 2'd1;
      default: return 2'd3;
    endcase
  endfunction

  assign halted_o = (state_q == S_HALT);
  assign fault_o = (state_q == S_FAULT);
  assign ip_o = start_ip_q;
  assign addr_o = RESET_CS_BASE | {16'd0, ip_q[15:4], 4'd0};
  assign need_byte_c = (state_q == S_FETCH) && byte_req && (length_q != 4'd15);
  assign fetch_o = need_byte_c && !ram_code_q;
  assign ram_fetch_c = need_byte_c && ram_code_q && (ip_q <= DATA_LAST);
  assign byte_valid = (ram_fetch_c && mem_done_i) ||
                      (((state_q == S_WAIT) || (fetch_o && ready_i)) && valid_i && !err_i);
  // D_POST is an internal decoder step. It requires the enable but does
  // not consume another byte or advance the architectural instruction IP.
  assign dec_advance_c = byte_valid || ((state_q == S_FETCH) && !byte_req && !decoded);
  xilian32_decoder u_dec (
    .clk_i(clk_i), .rst_ni(rst_ni), .start_i(state_q == S_START), .d32_i(mode32_q),
    .byte_req_o(byte_req), .byte_valid_i(dec_advance_c),
    .byte_i(ram_code_q ? mem_rdata_i : line_i[{ip_q[3:0], 3'b000} +: 8]),
    .dec_o(d), .done_o(decoded)
  );

  assign src_width_c = ((d.op == OP_MOVZX) || (d.op == OP_MOVSX)) ?
                       (d.alu_sel[0] ? WIDTH_16 : WIDTH_8) : d.width;
  assign ra_c = (state_q == S_ADDRESS) ? d.ea_base : reg_num_f(d.reg_f, d.width);
  assign rb_c = (state_q == S_ADDRESS) ? d.ea_index : reg_num_f(d.rm_f, src_width_c);
  assign rc_c = reg_num_f(wb_idx_q, wb_width_q);
  assign eax = gprs[31:0];
  assign ecx = gprs[63:32];
  assign edx = gprs[95:64];
  assign esp = gprs[159:128];
  assign eax_o = eax;
  assign reg_c = narrow_f(raw_a, d.reg_f[2], d.width);
  assign rm_c = narrow_f(raw_b, d.rm_f[2], src_width_c);
  assign acc_c = narrow_f(eax, 1'b0, d.width);

  always_comb begin
    merged_c = raw_c;
    case (wb_width_q)
      WIDTH_8: begin
        if (wb_idx_q[2]) merged_c[15:8] = wb_data_q[7:0];
        else merged_c[7:0] = wb_data_q[7:0];
      end
      WIDTH_16: merged_c[15:0] = wb_data_q[15:0];
      default: merged_c = wb_data_q;
    endcase
  end
  xilian32_regfile u_regs (
    .clk_i(clk_i), .rst_ni(rst_ni), .we_i(state_q == S_WB),
    .waddr_i({1'b0, rc_c}), .wdata_i(merged_c), .raddr_a_i({1'b0, ra_c}),
    .raddr_b_i({1'b0, rb_c}), .raddr_c_i({1'b0, rc_c}), .rdata_a_o(raw_a),
    .rdata_b_o(raw_b), .rdata_c_o(raw_c), .gprs_o(gprs)
  );

  // Store and load hold the byte request constant until completion.
  // Fetch and data occupy disjoint states. Read every byte afresh, including
  // code modified by a preceding store. No line buffer can hide that write.
  assign mem_req_o = EXTERNAL_RAM && (ram_fetch_c || (state_q == S_LOAD) ||
                                     (state_q == S_STORE));
  assign mem_we_o = (state_q == S_STORE);
  assign mem_addr_o = ram_fetch_c ? ip_q[22:0] : (address_q[22:0] + {21'd0, byte_index_q});
  assign mem_wdata_o = data_q[7:0];

  // Scratch boots cleared. The SDRAM guest fills memory before reading it.
  always_ff @(posedge clk_i) begin
    if (EXTERNAL_RAM) begin
      if ((state_q == S_LOAD) && mem_done_i) ram_byte_q <= mem_rdata_i;
    end else if (state_q == S_CLEAR) ram_q[ram_addr_q] <= 8'd0;
    else if (state_q == S_STORE) ram_q[ram_addr_q] <= data_q[7:0];
    else if (state_q == S_LOAD) ram_byte_q <= ram_q[ram_addr_q];
  end
  assign flat32_c = UNIFIED && EXTERNAL_RAM && mode32_q && ram_code_q;
  assign table_op_c = (d.op == OP_LIDT) || (d.op == OP_SIDT);
  assign trap_c = flat32_c && (table_op_c || (d.op == OP_INT) || (d.op == OP_IRET) ||
                               (d.op == OP_INT3) || (d.op == OP_INTO));
  assign vector_c = (d.op == OP_INT3) ? 8'd3 : (d.op == OP_INTO) ? 8'd4 : d.imm[7:0];
  assign gate_addr_c = idt_base_q + {21'd0, vector_c, 3'b000};
  always_comb begin
    saved_flags_c = 32'h0000_0002;
    saved_flags_c[0] = flags_q.cf;
    saved_flags_c[2] = flags_q.pf;
    saved_flags_c[4] = flags_q.af;
    saved_flags_c[6] = flags_q.zf;
    saved_flags_c[7] = flags_q.sf;
    saved_flags_c[11] = flags_q.of;
  end
  assign indirect_push_c = mode32_q && ((d.op == OP_CALL_RM) || (d.op == OP_PUSH_RM));
  assign return_c = (d.op == OP_RET) || (mode32_q && (d.op == OP_RET_IMM));
  assign push_c = (d.op == OP_PUSH_REG) || (d.op == OP_PUSH_IMM) ||
                  (d.op == OP_CALL_REL) || indirect_push_c;
  assign pop_c = (d.op == OP_POP_REG) || return_c || (mode32_q && (d.op == OP_LEAVE));
  assign stack_c = (push_c && !indirect_push_c) || pop_c;
  assign stack_step_c = (d.width == WIDTH_32) ? 32'd4 : 32'd2;
  assign stack_base_c = (mode32_q && (d.op == OP_LEAVE)) ? gprs[191:160] : esp;
  assign stack_after_c = push_c ? (stack_base_c - stack_step_c) :
                         (stack_base_c + stack_step_c +
                          ((d.op == OP_RET_IMM) ? {16'd0, d.imm[15:0]} : 32'd0));
  assign stack_addr_c = mode32_q ? (push_c ? stack_after_c : stack_base_c) :
                        {16'd0, push_c ? stack_after_c[15:0] : esp[15:0]};
  assign store_only_c = (d.op == OP_MOV_RM_REG) || (d.op == OP_MOV_RM_IMM) ||
                        (d.op == OP_SETCC) || (GS_TLS && (d.op == OP_MOV_RM_SREG));
  always_comb begin
    ea_c = d.ea_disp;
    if (d.ea_has_base) ea_c = ea_c + raw_a;
    if (d.ea_has_index) ea_c = ea_c + (raw_b << d.ea_scale);
    if (!d.addr32) ea_c[31:16] = 16'd0;
  end
  assign target_c = (d.width == WIDTH_32) ? (ip_q + d.imm) :
                    {16'd0, ip_q[15:0] + d.imm[15:0]};
  assign count_c = ecx - 32'd1;
  always_comb begin
    case (d.alu_sel[3:1])
      3'd0: cond_c = flags_q.of;
      3'd1: cond_c = flags_q.cf;
      3'd2: cond_c = flags_q.zf;
      3'd3: cond_c = flags_q.cf || flags_q.zf;
      3'd4: cond_c = flags_q.sf;
      3'd5: cond_c = flags_q.pf;
      3'd6: cond_c = flags_q.sf ^ flags_q.of;
      default: cond_c = flags_q.zf || (flags_q.sf ^ flags_q.of);
    endcase
    cond_c = cond_c ^ d.alu_sel[0];
    take_loop_c = d.addr32 ? (count_c != 32'd0) : (count_c[15:0] != 16'd0);
    case (d.alu_sel[1:0])
      2'd0: take_loop_c = take_loop_c && !flags_q.zf;
      2'd1: take_loop_c = take_loop_c && flags_q.zf;
      2'd3: take_loop_c = d.addr32 ? (ecx == 32'd0) : (ecx[15:0] == 16'd0);
      default: begin end
    endcase
  end

  assign io_port_o = d.alu_sel[1] ? edx[15:0] : {8'd0, d.imm[7:0]};
  assign gs_io_c = GS_TLS && flat32_c && (io_port_o >= 16'h00B0) &&
                   (io_port_o <= 16'h00B4);
  assign io_cs_o = (state_q == S_EXEC) && (d.width == WIDTH_8) && !gs_io_c &&
                   ((d.op == OP_IN) || (d.op == OP_OUT));
  assign io_we_o = (d.op == OP_OUT);
  assign io_data_o = eax[7:0];

  // Select operands once for the shared ALU. CMP and TEST never write data.
  always_comb begin
    alu_a_c = rm_q;
    alu_b_c = d.imm;
    case (d.op)
      OP_ALU_RM_REG, OP_TEST_RM_REG: alu_b_c = reg_q;
      OP_ALU_REG_RM: begin
        alu_a_c = reg_q;
        alu_b_c = rm_q;
      end
      OP_ALU_ACC_IMM, OP_TEST_ACC_IMM: alu_a_c = acc_c;
      OP_UNARY_REG: alu_a_c = reg_q;
      default: begin end
    endcase
    case (d.alu_sel[2:0])
      3'd0: alu_op_c = ALU_ADD;
      3'd1: alu_op_c = ALU_OR;
      3'd2: alu_op_c = ALU_ADC;
      3'd3: alu_op_c = ALU_SBB;
      3'd4: alu_op_c = ALU_AND;
      3'd6: alu_op_c = ALU_XOR;
      default: alu_op_c = ALU_SUB;
    endcase
    case (d.op)
      OP_TEST_ACC_IMM, OP_TEST_RM_REG, OP_TEST_RM_IMM: alu_op_c = ALU_AND;
      OP_UNARY_REG, OP_UNARY_RM: begin
        case (d.alu_sel[1:0])
          2'd0: alu_op_c = ALU_INC_A;
          2'd1: alu_op_c = ALU_DEC_A;
          2'd2: alu_op_c = ALU_NOT_A;
          default: alu_op_c = ALU_NEG_A;
        endcase
      end
      default: begin end
    endcase
    carry_c = flags_q.cf && ((alu_op_c == ALU_ADC) || (alu_op_c == ALU_SBB) ||
                             (alu_op_c == ALU_INC_A) || (alu_op_c == ALU_DEC_A));
  end
  xilian32_alu u_alu (
    .op_i(alu_op_c), .width_i(d.width), .a_i(alu_a_c), .b_i(alu_b_c),
    .carry_in_i(carry_c), .result_o(alu_res), .flags_o(alu_flags)
  );

  // One shift per cycle avoids barrel shifters and variable modulo operators.
  assign shift_count_c = d.alu_sel[3] ? ecx[4:0] : (d.alu_sel[4] ? 5'd1 : d.imm[4:0]);
  // A full left rotation visits the original bits from width-1 down to 0.
  // Ignore the upper index bits, including bit 4 for a 16-bit destination.
  assign bit_op_c = REG_BITOPS && ((d.op == OP_BT_RM_REG) || (d.op == OP_BT_RM_IMM));
  assign bit_index_c = (d.op == OP_BT_RM_IMM) ? d.imm[4:0] : reg_q[4:0];
  assign bit_hit_c = (shift_left_q[3:0] == bit_index_c[3:0]) &&
                     ((d.width == WIDTH_16) || (shift_left_q[4] == bit_index_c[4]));
  always_comb begin
    mask_c = narrow_f(32'hFFFF_FFFF, 1'b0, d.width);
    case (d.width)
      WIDTH_8: msb_c = shift_q[7];
      WIDTH_16: msb_c = shift_q[15];
      default: msb_c = shift_q[31];
    endcase
    shifted_c = {shift_q[30:0], 1'b0};
    shift_cf_c = msb_c;
    shift_msb_c = 1'b0;
    case (bit_op_c ? 3'd0 : d.alu_sel[2:0])
      3'd0: shifted_c[0] = msb_c;
      3'd2: shifted_c[0] = shift_cf_q;
      3'd1, 3'd3, 3'd5, 3'd7: begin
        shift_cf_c = shift_q[0];
        shifted_c = {1'b0, shift_q[31:1]};
        case (d.alu_sel[2:0])
          3'd1: shift_msb_c = shift_q[0];
          3'd3: shift_msb_c = shift_cf_q;
          3'd7: shift_msb_c = msb_c;
          default: shift_msb_c = 1'b0;
        endcase
        case (d.width)
          WIDTH_8: shifted_c[7] = shift_msb_c;
          WIDTH_16: shifted_c[15] = shift_msb_c;
          default: shifted_c[31] = shift_msb_c;
        endcase
      end
      default: begin end
    endcase
    if (bit_op_c) begin
      // Latch the old bit once. Change only the bit re-entering the shifter.
      if (!bit_hit_c) shift_cf_c = shift_cf_q;
      else begin
        case (d.alu_sel[1:0])
          2'd1: shifted_c[0] = 1'b1;
          2'd2: shifted_c[0] = 1'b0;
          2'd3: shifted_c[0] = !msb_c;
          default: shifted_c[0] = msb_c;
        endcase
      end
    end
    shifted_c = shifted_c & mask_c;
  end

  assign md_multi_c = (d.op == OP_IMUL_R_RM) || (d.op == OP_IMUL_R_RM_IMM);
  assign md_start_c = (state_q == S_EXEC) && !md_busy &&
                      (md_multi_c || (d.op == OP_MUL_RM) || (d.op == OP_IMUL_RM) ||
                       (d.op == OP_DIV_RM) || (d.op == OP_IDIV_RM));
  always_comb begin
    case (d.op)
      OP_MUL_RM: md_op_c = 2'd0;
      OP_DIV_RM: md_op_c = 2'd2;
      OP_IDIV_RM: md_op_c = 2'd3;
      default: md_op_c = 2'd1;
    endcase
    md_upper_c = (d.width == WIDTH_8) ? {24'd0, eax[15:8]} : edx;
    md_a_c = md_multi_c ? reg_q : acc_c;
    md_b_c = rm_q;
    if (d.op == OP_IMUL_R_RM_IMM) begin
      md_a_c = rm_q;
      md_b_c = d.imm;
    end
  end
  xilian32_muldiv_iter u_md (
    .clk_i(clk_i), .rst_ni(rst_ni), .start_i(md_start_c), .op_i(md_op_c),
    .width_i(d.width), .a_i(md_a_c), .b_i(md_b_c), .hi_i(md_upper_c),
    .busy_o(md_busy), .done_o(md_done), .lo_o(md_lo), .hi_o(md_hi),
    .overflow_o(md_ovf), .div_error_o(md_err)
  );

  task automatic write_reg_f(input logic [2:0] idx, input logic [31:0] value,
                             input xilian32_width_e width);
    wb_idx_q <= idx;
    wb_data_q <= value;
    wb_width_q <= width;
    state_q <= S_WB;
  endtask

  // Reuse the byte-serial load/store path. Advance only after all four
  // completions. During a trap reg_q holds the saved IP or the gate target.
  task automatic trap_word_f(input trap_step_e step, input logic [31:0] addr,
                             input logic store, input logic [31:0] value);
    trap_step_q <= step;
    address_q <= addr;
    byte_index_q <= 2'd0;
    last_q <= 2'd3;
    data_q <= value;
    state_q <= store ? S_STORE : S_LOAD;
  endtask

  task automatic write_rm_f(input logic [31:0] value);
    if (d.is_mem) begin
      data_q <= value;
      ram_addr_q <= address_q[12:0];
      byte_index_q <= 2'd0;
      state_q <= S_STORE;
    end else begin
      write_reg_f(d.rm_f, value, d.width);
    end
  endtask

  assign unused_c = &{1'b0, d.imm2, d.rep, d.repne, d.ea_ss_default, d.alu_sel[7:5],
                      gprs[255:160], gprs[127:96], flags_q.af};
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= S_CLEAR;
      gs_stage_q <= 24'd0;
      gs_base_q <= 23'd0;
      gs_valid_q <= 1'b0;
      gs_loaded_q <= 1'b0;
      trap_step_q <= T_GATE_LO;
      idt_base_q <= 32'd0;
      idt_limit_q <= 16'h0407;
      idt_loaded_q <= 1'b0;
      ip_q <= RESET_EIP;
      mode32_q <= 1'b0;
      ram_code_q <= 1'b0;
      exit_status_q <= 2'd0;
      start_ip_q <= RESET_EIP[15:0];
      length_q <= 4'd0;
      flags_q <= '0;
      reg_q <= 32'd0;
      rm_q <= 32'd0;
      address_q <= 32'd0;
      ram_addr_q <= 13'd0;
      byte_index_q <= 2'd0;
      last_q <= 2'd0;
      data_q <= 32'd0;
      sp_next_q <= 32'd0;
      wb_idx_q <= 3'd0;
      wb_width_q <= WIDTH_16;
      wb_data_q <= 32'd0;
      second_q <= 1'b0;
      second_idx_q <= 3'd0;
      second_data_q <= 32'd0;
      shift_q <= 32'd0;
      shift_cf_q <= 1'b0;
      shift_left_q <= 5'd0;
    end else begin
      case (state_q)
        S_CLEAR: begin
          ram_addr_q <= ram_addr_q + 13'd1;
          if (EXTERNAL_RAM || (&ram_addr_q)) state_q <= S_START;
        end
        S_START: begin
          start_ip_q <= ip_q[15:0];
          length_q <= 4'd0;
          state_q <= S_FETCH;
        end
        S_FETCH, S_WAIT: begin
          if (decoded) begin
            state_q <= S_ADDRESS;
          end else if (byte_valid) begin
            if (ram_code_q) ip_q <= ip_q + 32'd1;
            else ip_q <= {16'd0, ip_q[15:0] + 16'd1};
            length_q <= length_q + 4'd1;
            state_q <= S_FETCH;
          end else if ((state_q == S_WAIT) || (fetch_o && ready_i)) begin
            state_q <= valid_i && err_i ? S_FAULT : S_WAIT;
          end else if (byte_req && ((length_q == 4'd15) ||
                                    (ram_code_q && (ip_q > DATA_LAST)))) begin
            state_q <= S_FAULT;
          end
        end
        S_ADDRESS: begin
          address_q <= stack_c ? stack_addr_c : ea_c;
          sp_next_q <= mode32_q ? stack_after_c : {esp[31:16], stack_after_c[15:0]};
          last_q <= last_byte_f(src_width_c);
          if (GS_TLS && flat32_c && d.is_mem && (d.seg == 3'd5) && (d.op != OP_LEA))
            state_q <= S_GS;
          else state_q <= S_PREP;
        end
        S_GS: begin
          // TLS displacements may be negative. Wrap at 32 bits before the
          // normal whole-access range check. Implicit stack accesses stay flat.
          address_q <= address_q + {9'd0, gs_base_q};
          state_q <= gs_loaded_q ? S_PREP : S_FAULT;
        end
        S_PREP: begin
          reg_q <= reg_c;
          rm_q <= d.is_mem ? 32'd0 : rm_c;
          byte_index_q <= 2'd0;
          ram_addr_q <= address_q[12:0];
          data_q <= 32'd0;
          // Validate the whole range before modifying flags, SP or RAM.
          if (d.lock || (d.width == WIDTH_64) ||
              (bit_op_c && (!flat32_c || d.is_mem || (d.width == WIDTH_8))) ||
              (!ram_code_q && (d.width == WIDTH_32) && (stack_c && !((d.op == OP_PUSH_REG) ||
               (d.op == OP_POP_REG) || (d.op == OP_PUSH_IMM)))) ||
              (!ram_code_q && ((d.op == OP_JMP_REL) || (d.op == OP_JCC_REL)) && (d.width == WIDTH_32))) begin
            state_q <= S_FAULT;
          end else if (d.op == OP_LEA) begin
            if (d.is_mem) write_reg_f(d.reg_f, address_q, d.width);
            else state_q <= S_FAULT;
          end else if ((stack_c || d.is_mem) &&
                       ((address_q > (DATA_LAST - {30'd0, last_q})) ||
                        (d.is_mem && (d.seg == 3'd1)))) begin
            state_q <= S_FAULT;
          end else if (table_op_c) begin
            // Validate all six bytes before issuing even the first SIDT store.
            if (!flat32_c || !d.is_mem || (d.width != WIDTH_32) ||
                d.rep || d.repne || (address_q > DATA_LAST - 32'd5)) begin
              state_q <= S_FAULT;
            end else begin
              trap_step_q <= T_IDT_LIMIT;
              last_q <= 2'd1;
              data_q <= {16'd0, idt_limit_q};
              state_q <= (d.op == OP_SIDT) ? S_STORE : S_LOAD;
            end
          end else if (push_c && !indirect_push_c) begin
            case (d.op)
              OP_CALL_REL: data_q <= ip_q;
              OP_PUSH_IMM: data_q <= d.imm;
              default: data_q <= reg_c;
            endcase
            state_q <= S_STORE;
          end else if (pop_c || (d.is_mem && !store_only_c)) begin
            state_q <= S_LOAD;
          end else begin
            state_q <= S_EXEC;
          end
        end
        S_LOAD: begin
          if (!EXTERNAL_RAM || mem_done_i) state_q <= S_CAPTURE;
        end
        S_CAPTURE: begin
          if (pop_c || trap_c) data_q[{byte_index_q, 3'b000} +: 8] <= ram_byte_q;
          else rm_q[{byte_index_q, 3'b000} +: 8] <= ram_byte_q;
          if (byte_index_q == last_q) state_q <= trap_c ? S_TRAP : (pop_c ? S_STACK : S_EXEC);
          else begin
            ram_addr_q <= ram_addr_q + 13'd1;
            byte_index_q <= byte_index_q + 2'd1;
            state_q <= S_LOAD;
          end
        end
        S_STORE: begin
          if (!EXTERNAL_RAM || mem_done_i) begin
            if (byte_index_q == last_q) state_q <= trap_c ? S_TRAP : (push_c ? S_STACK : S_START);
            else begin
              data_q <= {8'd0, data_q[31:8]};
              ram_addr_q <= ram_addr_q + 13'd1;
              byte_index_q <= byte_index_q + 2'd1;
            end
          end
        end
        S_TRAP: begin
          case (trap_step_q)
            T_IDT_LIMIT: begin
              reg_q <= data_q;
              trap_word_f(T_IDT_BASE, address_q + 32'd2, d.op == OP_SIDT, idt_base_q);
            end
            T_IDT_BASE: begin
              if (d.op == OP_LIDT) begin
                idt_limit_q <= reg_q[15:0];
                idt_base_q <= data_q;
                idt_loaded_q <= 1'b1;
              end
              state_q <= S_START;
            end
            T_GATE_LO: begin
              reg_q <= data_q;
              trap_word_f(T_GATE_HI, address_q + 32'd4, 1'b0, 32'd0);
            end
            T_GATE_HI: begin
              // Validate the complete gate and stack before the first store.
              if ((reg_q[31:16] != 16'd8) || ((data_q[15:0] != 16'h8E00) &&
                  (data_q[15:0] != 16'h8F00)) ||
                  ({data_q[31:16], reg_q[15:0]} > DATA_LAST)) begin
                state_q <= S_FAULT;
              end else begin
                reg_q <= {data_q[31:16], reg_q[15:0]};
                trap_word_f(T_PUSH_FLAGS, esp - 32'd4, 1'b1, saved_flags_c);
              end
            end
            T_PUSH_FLAGS: trap_word_f(T_PUSH_CS, esp - 32'd8, 1'b1, 32'd8);
            T_PUSH_CS: trap_word_f(T_PUSH_IP, esp - 32'd12, 1'b1, ip_q);
            T_PUSH_IP: begin
              ip_q <= reg_q;
              write_reg_f(3'd4, esp - 32'd12, WIDTH_32);
            end
            T_POP_IP: begin
              reg_q <= data_q;
              trap_word_f(T_POP_CS, esp + 32'd4, 1'b0, 32'd0);
            end
            T_POP_CS: begin
              if ((reg_q > DATA_LAST) || (data_q[15:0] != 16'd8)) state_q <= S_FAULT;
              else trap_word_f(T_POP_FLAGS, esp + 32'd8, 1'b0, 32'd0);
            end
            T_POP_FLAGS: begin
              flags_q.cf <= data_q[0];
              flags_q.pf <= data_q[2];
              flags_q.af <= data_q[4];
              flags_q.zf <= data_q[6];
              flags_q.sf <= data_q[7];
              flags_q.of <= data_q[11];
              ip_q <= reg_q;
              write_reg_f(3'd4, esp + 32'd12, WIDTH_32);
            end
            default: state_q <= S_FAULT;
          endcase
        end
        S_STACK: begin
          if (d.op == OP_CALL_REL) ip_q <= target_c;
          if (d.op == OP_CALL_RM) ip_q <= rm_q;
          if (return_c) ip_q <= data_q;
          if ((d.op == OP_POP_REG) && (d.reg_f == 3'd4)) begin
            write_reg_f(3'd4, data_q, d.width);
          end else begin
            write_reg_f(3'd4, sp_next_q, WIDTH_32);
            if ((d.op == OP_POP_REG) || (d.op == OP_LEAVE)) begin
              second_q <= 1'b1;
              second_idx_q <= (d.op == OP_LEAVE) ? 3'd5 : d.reg_f;
              second_data_q <= data_q;
            end
          end
        end
        S_EXEC: begin
          case (d.op)
            OP_INT, OP_INT3, OP_INTO: begin
              if (!trap_c || (d.width != WIDTH_32) ||
                  (length_q != ((d.op == OP_INT) ? 4'd2 : 4'd1))) begin
                state_q <= S_FAULT;
              end else if ((d.op == OP_INTO) && !flags_q.of) begin
                state_q <= S_START;
              end else if ((!idt_loaded_q && (vector_c != 8'h80)) ||
                           ({5'd0, vector_c, 3'b111} > idt_limit_q) ||
                           (idt_base_q > DATA_LAST) || (gate_addr_c > DATA_LAST - 32'd7) ||
                           (ip_q > DATA_LAST) || (esp < 32'd12) || (esp > DATA_LAST + 32'd1)) begin
                state_q <= S_FAULT;
              end else begin
                trap_word_f(T_GATE_LO, gate_addr_c, 1'b0, 32'd0);
              end
            end
            OP_IRET: begin
              if (trap_c && (d.width == WIDTH_32) && (length_q == 4'd1) &&
                  (esp <= DATA_LAST - 32'd11))
                trap_word_f(T_POP_IP, esp, 1'b0, 32'd0);
              else state_q <= S_FAULT;
            end
            // External interrupts are permanently disabled in this profile.
            OP_NOP, OP_CLI: state_q <= S_START;
            OP_HLT: state_q <= S_HALT;
            OP_CLC, OP_STC, OP_CMC: begin
              flags_q.cf <= (d.op == OP_CMC) ? !flags_q.cf : (d.op == OP_STC);
              state_q <= S_START;
            end
            OP_MOV_REG_IMM: write_reg_f(d.reg_f, d.imm, d.width);
            OP_MOV_REG_RM: write_reg_f(d.reg_f, rm_q, d.width);
            OP_MOV_RM_IMM: write_rm_f(d.imm);
            OP_MOV_RM_REG: write_rm_f(reg_q);
            OP_MOV_SREG_RM: begin
              if (GS_TLS && flat32_c && (d.alu_sel[2:0] == 3'd5) &&
                  ((rm_q[15:0] == 16'd0) || (gs_valid_q && (rm_q[15:0] == GS_SELECTOR)))) begin
                gs_loaded_q <= rm_q[15:0] != 16'd0;
                state_q <= S_START;
              end else state_q <= S_FAULT;
            end
            OP_MOV_RM_SREG: begin
              if (GS_TLS && flat32_c && (d.alu_sel[2:0] == 3'd5))
                write_rm_f({16'd0, gs_loaded_q ? GS_SELECTOR : 16'd0});
              else state_q <= S_FAULT;
            end
            OP_XCHG_REG, OP_XCHG_RM_REG: begin
              if (GS_TLS && flat32_c && !d.is_mem) begin
                // Both sources were sampled before the first writeback.
                write_reg_f(d.reg_f, rm_q, d.width);
                second_q <= 1'b1;
                second_idx_q <= d.rm_f;
                second_data_q <= reg_q;
              end else state_q <= S_FAULT;
            end
            OP_SETCC: write_rm_f({31'd0, cond_c});
            OP_MOVZX: write_reg_f(d.reg_f, rm_q, d.width);
            OP_MOVSX: begin
              if (d.alu_sel[0]) write_reg_f(d.reg_f, {{16{rm_q[15]}}, rm_q[15:0]}, d.width);
              else write_reg_f(d.reg_f, {{24{rm_q[7]}}, rm_q[7:0]}, d.width);
            end
            OP_BSWAP: write_reg_f(d.reg_f, {reg_q[7:0], reg_q[15:8], reg_q[23:16],
                                            reg_q[31:24]}, WIDTH_32);
            OP_CBW_CWDE: begin
              if (d.width == WIDTH_16) write_reg_f(3'd0, {{24{eax[7]}}, eax[7:0]}, WIDTH_16);
              else write_reg_f(3'd0, {{16{eax[15]}}, eax[15:0]}, WIDTH_32);
            end
            OP_CWD_CDQ: write_reg_f(3'd2, {32{(d.width == WIDTH_16) ? eax[15] : eax[31]}},
                                    d.width);
            OP_JMP_FAR: begin
              // The ROM can select flat 32-bit defaults. No segment tables.
              if (UNIFIED && EXTERNAL_RAM && (d.width == WIDTH_16) &&
                  ((d.imm[31:16] == 16'd0) ||
                   (!ram_code_q && (d.imm[31:16] == 16'd8)))) begin
                mode32_q <= d.imm[19];
                ram_code_q <= 1'b1;
                ip_q <= {16'd0, d.imm[15:0]};
                state_q <= S_START;
              end else state_q <= S_FAULT;
            end
            OP_CALL_RM, OP_PUSH_RM: begin
              if (!indirect_push_c || (sp_next_q > DATA_LAST - {30'd0, last_q}) ||
                  ((d.op == OP_CALL_RM) && (rm_q > DATA_LAST))) begin
                state_q <= S_FAULT;
              end else begin
                address_q <= sp_next_q;
                byte_index_q <= 2'd0;
                data_q <= (d.op == OP_CALL_RM) ? ip_q : rm_q;
                state_q <= S_STORE;
              end
            end
            OP_JMP_RM: begin
              if (ram_code_q && (rm_q <= DATA_LAST)) begin
                ip_q <= rm_q;
                state_q <= S_START;
              end else state_q <= S_FAULT;
            end
            OP_JMP_REL, OP_JCC_REL: begin
              if ((d.op == OP_JMP_REL) || cond_c) ip_q <= target_c;
              state_q <= S_START;
            end
            OP_LOOP: begin
              if (take_loop_c) ip_q <= target_c;
              if (d.alu_sel[1:0] == 2'd3) state_q <= S_START;
              else write_reg_f(3'd1, count_c, d.addr32 ? WIDTH_32 : WIDTH_16);
            end
            OP_ALU_RM_REG, OP_ALU_REG_RM, OP_ALU_RM_IMM, OP_ALU_ACC_IMM,
            OP_UNARY_REG, OP_UNARY_RM, OP_TEST_ACC_IMM, OP_TEST_RM_REG,
            OP_TEST_RM_IMM: state_q <= S_ALU;
            OP_MUL_RM, OP_IMUL_RM, OP_DIV_RM, OP_IDIV_RM,
            OP_IMUL_R_RM, OP_IMUL_R_RM_IMM: state_q <= S_MULDIV;
            OP_BT_RM_REG, OP_BT_RM_IMM: begin
              if (REG_BITOPS) begin
                shift_q <= rm_q;
                shift_left_q <= (d.width == WIDTH_16) ? 5'd15 : 5'd31;
                state_q <= S_SHIFT;
              end else state_q <= S_FAULT;
            end
            OP_SHIFT_RM: begin
              shift_q <= rm_q;
              shift_left_q <= shift_count_c;
              shift_cf_q <= flags_q.cf;
              state_q <= (shift_count_c == 5'd0) ? S_START : S_SHIFT;
            end
            OP_IN, OP_OUT: begin
              if (d.width != WIDTH_8) state_q <= S_FAULT;
              else if (gs_io_c && (d.op == OP_IN)) begin
                write_reg_f(3'd0, (io_port_o == 16'h00B0) ? 32'h0000_0067 : 32'd0, WIDTH_8);
              end else if (gs_io_c) begin
                state_q <= S_START;
                case (io_port_o)
                  16'h00B1: gs_stage_q[7:0] <= eax[7:0];
                  16'h00B2: gs_stage_q[15:8] <= eax[7:0];
                  16'h00B3: gs_stage_q[23:16] <= eax[7:0];
                  16'h00B4: begin
                    if (eax[7:0] == 8'd0) begin
                      gs_stage_q <= 24'd0;
                      gs_base_q <= 23'd0;
                      gs_valid_q <= 1'b0;
                      gs_loaded_q <= 1'b0;
                    end else if ((eax[7:0] == 8'd1) && !gs_stage_q[23]) begin
                      gs_base_q <= gs_stage_q[22:0];
                      gs_valid_q <= 1'b1;
                    end else state_q <= S_FAULT;
                  end
                  default: state_q <= S_FAULT;
                endcase
              end else if (UNIFIED && d.op == OP_IN && io_port_o == 16'h0081)
                write_reg_f(3'd0, {30'd0, exit_status_q}, WIDTH_8);
              else if (d.op == OP_IN) write_reg_f(3'd0, {24'd0, io_data_i}, WIDTH_8);
              else state_q <= S_START;
            end
            default: state_q <= S_FAULT;
          endcase
        end
        S_ALU: begin
          if (alu_op_c != ALU_NOT_A) flags_q <= alu_flags;
          case (d.op)
            OP_TEST_ACC_IMM, OP_TEST_RM_REG, OP_TEST_RM_IMM: state_q <= S_START;
            OP_UNARY_REG: write_reg_f(d.reg_f, alu_res, d.width);
            OP_UNARY_RM: write_rm_f(alu_res);
            default: begin
              if (d.alu_sel[2:0] == 3'd7) state_q <= S_START;
              else if (d.op == OP_ALU_ACC_IMM) write_reg_f(3'd0, alu_res, d.width);
              else if (d.op == OP_ALU_REG_RM) write_reg_f(d.reg_f, alu_res, d.width);
              else write_rm_f(alu_res);
            end
          endcase
        end
        S_SHIFT: begin
          shift_q <= shifted_c;
          shift_cf_q <= shift_cf_c;
          shift_left_q <= shift_left_q - 5'd1;
          if (bit_op_c) begin
            if (shift_left_q == 5'd0) begin
              flags_q.cf <= shift_cf_c;
              if (d.alu_sel[1:0] == 2'd0) state_q <= S_START;
              else write_reg_f(d.rm_f, shifted_c, d.width);
            end
          end else if (shift_left_q == 5'd1) begin
            flags_q.cf <= shift_cf_c;
            if (d.alu_sel[2]) begin
              flags_q.zf <= (shifted_c == 32'd0);
              flags_q.pf <= ~^shifted_c[7:0];
              flags_q.sf <= |(shifted_c & (mask_c ^ (mask_c >> 1)));
            end
            if (shift_count_c == 5'd1) begin
              if (d.alu_sel[0]) flags_q.of <= msb_c ^ shift_msb_c;
              else flags_q.of <= msb_c ^ (|(shifted_c & (mask_c ^ (mask_c >> 1))));
            end
            write_rm_f(shifted_c);
          end
        end
        S_MULDIV: begin
          if (md_done) begin
            if (md_err) state_q <= S_FAULT;
            else begin
              if (!md_op_c[1]) begin
                flags_q.cf <= md_ovf;
                flags_q.of <= md_ovf;
              end
              if (md_multi_c) write_reg_f(d.reg_f, md_lo, d.width);
              else if (d.width == WIDTH_8) begin
                write_reg_f(3'd0, {16'd0, md_hi[7:0], md_lo[7:0]}, WIDTH_16);
              end else begin
                write_reg_f(3'd0, md_lo, d.width);
                second_q <= 1'b1;
                second_idx_q <= 3'd2;
                second_data_q <= md_hi;
              end
            end
          end
        end
        S_WB: begin
          if (second_q) begin
            wb_idx_q <= second_idx_q;
            wb_width_q <= d.width;
            wb_data_q <= second_data_q;
            second_q <= 1'b0;
          end else begin
            state_q <= S_START;
          end
        end
        S_HALT, S_FAULT: begin
          if (UNIFIED && ram_code_q) begin
            gs_stage_q <= 24'd0;
            gs_base_q <= 23'd0;
            gs_valid_q <= 1'b0;
            gs_loaded_q <= 1'b0;
            idt_base_q <= 32'd0;
            idt_limit_q <= 16'h0407;
            idt_loaded_q <= 1'b0;
            exit_status_q <= (state_q == S_HALT) ? 2'd1 : 2'd2;
            mode32_q <= 1'b0;
            ram_code_q <= 1'b0;
            ip_q <= RESET_EIP;
            flags_q <= '0;
            state_q <= S_START;
          end
        end
        default: state_q <= S_FAULT;
      endcase
    end
  end
endmodule : xilian32_compact
`endif
