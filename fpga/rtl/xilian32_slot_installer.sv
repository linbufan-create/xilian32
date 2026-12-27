// Temporary SRAM installer. No erase opcode or host-supplied address.
// Only complete pages advance the saturating cursor. Reset requires a blank check.
// The upper-only build hardwires address bit 17 high to protect recovery.
// Desktop-only builds force bits 23:17 to 0x22, covering 0x440000..0x45FFFF.
module xilian32_slot_installer #(
  parameter bit UPPER_ONLY = 1'b0,
  parameter bit DESKTOP_SLOT = 1'b0
) (
  input  logic       clk_i, rst_ni,
  input  logic       cs_i, we_i, data_port_i,
  input  logic [7:0] wdata_i,
  output logic [7:0] rdata_o,
  input  logic       flash_miso_i,
  output logic       flash_cs_no, flash_clk_o, flash_mosi_o
);
  typedef enum logic [2:0] {IDLE, ENABLE, STATUS, RESULT, ADDRESS, WAIT_DATA, PROGRAM_BYTE} state_e;
  state_e state_q;
  logic [10:0] page_q;
  logic [7:0] count_q, rx_q, rd_data;
  logic [31:0] tx_q;
  logic [5:0] bits_q;
  logic [1:0] phase_q;
  logic rd_ss_n, rd_clk, rd_mosi;
  logic page_allowed;
  logic [23:0] program_addr;

  // Conflicting build options disable both WREN and Page Program.
  assign page_allowed = !(UPPER_ONLY && DESKTOP_SLOT) &&
                        (DESKTOP_SLOT ? page_q < 11'd512 : !page_q[10]);
  assign program_addr = DESKTOP_SLOT ? {7'h22,page_q[8:0],8'd0} :
                        {6'b010000,(UPPER_ONLY | page_q[9]),page_q[8:0],8'd0};
  xilian32_flash_reader #(.DESKTOP_SLOT(DESKTOP_SLOT)) reader (
    .clk_i(clk_i), .rst_ni(rst_ni), .cs_i(cs_i && state_q == IDLE), .we_i(we_i),
    .data_port_i(data_port_i), .wdata_i(wdata_i), .rdata_o(rd_data),
    .flash_miso_i(flash_miso_i), .flash_cs_no(rd_ss_n),
    .flash_clk_o(rd_clk), .flash_mosi_o(rd_mosi)
  );
  assign flash_cs_no = state_q == IDLE ? rd_ss_n : state_q == RESULT;
  assign flash_clk_o = state_q == IDLE ? rd_clk : phase_q[1];
  assign flash_mosi_o = state_q == IDLE ? rd_mosi : tx_q[31];
  always_comb begin
    case (state_q)
      // Capability signature only when the shared NOR reader is also idle.
      IDLE: begin
        rdata_o = rd_data;
        if (rd_ss_n && data_port_i && (UPPER_ONLY ^ DESKTOP_SLOT))
          rdata_o = DESKTOP_SLOT ? 8'hB4 : 8'hB1;
      end
      RESULT: rdata_o = data_port_i ? rx_q : 8'hA3;
      WAIT_DATA: rdata_o = 8'hB3;
      default: rdata_o = 8'hB2;
    endcase
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= IDLE;
      page_q <= UPPER_ONLY ? 11'd512 : 11'd0;
      count_q <= 8'd0;
      rx_q <= 8'd0;
      tx_q <= 32'd0;
      bits_q <= 6'd0;
      phase_q <= 2'd0;
    end else begin
      case (state_q)
        IDLE: if (rd_ss_n && cs_i && we_i && !data_port_i) begin
          case (wdata_i)
            8'h10: if (page_allowed) begin
              state_q <= ENABLE;
              tx_q <= 32'h0600_0000;
              bits_q <= 6'd8;
            end
            8'h11: begin
              state_q <= STATUS;
              tx_q <= 32'h0500_0000;
              bits_q <= 6'd16;
            end
            8'h12: if (page_allowed) begin
              state_q <= ADDRESS;
              tx_q <= {8'h02,program_addr};
              bits_q <= 6'd32;
              count_q <= 8'd0;
            end
            default: begin end
          endcase
        end
        RESULT: if (cs_i && !we_i && data_port_i) state_q <= IDLE;
        WAIT_DATA: if (cs_i && we_i && data_port_i) begin
          tx_q <= {wdata_i,24'd0};
          bits_q <= 6'd8;
          state_q <= PROGRAM_BYTE;
        end
        ENABLE, STATUS, ADDRESS, PROGRAM_BYTE: begin
          phase_q <= phase_q + 2'd1;
          if (phase_q == 2'd2) rx_q <= {rx_q[6:0],flash_miso_i};
          if (phase_q == 2'd3) begin
            tx_q <= {tx_q[30:0],1'b0};
            bits_q <= bits_q - 6'd1;
            if (bits_q == 6'd1) begin
              case (state_q)
                STATUS: state_q <= RESULT;
                ADDRESS: state_q <= WAIT_DATA;
                PROGRAM_BYTE: begin
                  count_q <= count_q + 8'd1;
                  if (&count_q) begin
                    page_q <= page_q + 11'd1;
                    state_q <= IDLE;
                  end else state_q <= WAIT_DATA;
                end
                default: state_q <= IDLE;
              endcase
            end
          end
        end
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule : xilian32_slot_installer
