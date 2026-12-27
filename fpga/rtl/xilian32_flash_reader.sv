// Read-only SPI NOR boot port. Mode 0, MSB first, SCK = clk_i/4.
// Commands select JEDEC ID, the 256 KiB window or optional 128 KiB C slot.
// No raw SPI writes. The desktop address is fixed independently of BASE.
module xilian32_flash_reader #(
  parameter logic [23:0] BASE = 24'h40_0000,
  parameter bit DESKTOP_SLOT = 1'b0
) (
  input  logic       clk_i, rst_ni,
  input  logic       cs_i, we_i, data_port_i,
  input  logic [7:0] wdata_i,
  output logic [7:0] rdata_o,
  input  logic       flash_miso_i,
  output logic       flash_cs_no, flash_clk_o, flash_mosi_o
);
  typedef enum logic [1:0] {IDLE, SHIFT, READY} state_e;
  state_e state_q;
  logic [31:0] tx_q;
  logic [7:0] rx_q;
  logic [5:0] remaining_q;
  logic [1:0] phase_q;
  logic [17:0] index_q;
  logic id_q;
  logic desktop_read;

  assign desktop_read = DESKTOP_SLOT && wdata_i == 8'd3;
  assign flash_cs_no = state_q == IDLE;
  assign flash_clk_o = phase_q[1];
  assign flash_mosi_o = tx_q[31];
  assign rdata_o = data_port_i ? (state_q == READY ? rx_q : 8'hFF) :
                   {6'b101000,state_q != IDLE,state_q == READY};

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q <= IDLE;
      tx_q <= 32'd0;
      rx_q <= 8'd0;
      phase_q <= 2'd0;
      remaining_q <= 6'd0;
      index_q <= 18'd0;
      id_q <= 1'b0;
    end else if (cs_i && we_i && !data_port_i && wdata_i == 8'd0) begin
      state_q <= IDLE;
      phase_q <= 2'd0;
      tx_q <= 32'd0;
    end else begin
      case (state_q)
        IDLE: if (cs_i && we_i && !data_port_i &&
                  (wdata_i == 8'd1 || wdata_i == 8'd2 || desktop_read)) begin
          id_q <= wdata_i == 8'd1;
          // Seed the upper bit for half as many bytes before saturation.
          index_q <= {desktop_read,17'd0};
          tx_q <= wdata_i == 8'd1 ? 32'h9F00_0000 :
                  desktop_read ? 32'h0344_0000 : {8'h03,BASE};
          remaining_q <= wdata_i == 8'd1 ? 6'd16 : 6'd40;
          state_q <= SHIFT;
        end
        SHIFT: begin
          phase_q <= phase_q + 2'd1;
          // Sample a system clock after SCK rises. Advance MOSI on falling SCK.
          if (phase_q == 2'd2) rx_q <= {rx_q[6:0],flash_miso_i};
          if (phase_q == 2'd3) begin
            tx_q <= {tx_q[30:0],1'b0};
            remaining_q <= remaining_q - 6'd1;
            if (remaining_q == 6'd1) state_q <= READY;
          end
        end
        READY: if (cs_i && !we_i && data_port_i) begin
          if ((id_q && index_q == 18'd2) || (&index_q)) state_q <= IDLE;
          else begin
            index_q <= index_q + 18'd1;
            remaining_q <= 6'd8;
            state_q <= SHIFT;
          end
        end
        default: state_q <= IDLE;
      endcase
    end
  end
endmodule : xilian32_flash_reader
