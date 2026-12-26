// Read-only by default. SD v2 SPI, mode 0. 27 MHz / 72 = 375 kHz.
// Optional single-block CMD24 requires a one-shot arm and a nonzero LBA.
// 90h command/status, 91h clock/read byte, 92h..95h little-endian LBA.
`ifndef XILIAN32_SD_SPI_SV
`define XILIAN32_SD_SPI_SV
module xilian32_sd_spi #(
  parameter bit ALLOW_WRITE = 1'b0
) (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       wr_i,
  input  logic [2:0] addr_i,
  input  logic [7:0] data_i,
  output logic [7:0] data_o,
  output logic       sd_clk_o,
  output logic       sd_cs_no,
  output logic       sd_mosi_o,
  input  logic       sd_miso_i
);
  logic [31:0] lba_q;
  logic [47:0] frame_c, shift_q;
  logic [7:0] rx_q;
  logic [5:0] bits_q, divider_q;
  logic [1:0] miso_q;
  logic busy_c, allowed_c, armed_q;
  logic [9:0] tx_left_q;
  assign busy_c = bits_q != 6'd0;
  assign sd_mosi_o = shift_q[47];
  assign data_o = (addr_i == 3'd0) ? {6'b101001, sd_cs_no, busy_c} :
                  (addr_i == 3'd7 && ALLOW_WRITE) ? 8'hC7 : rx_q;

  always_comb begin
    frame_c = '1;
    allowed_c = 1'b1;
    case (data_i)
      8'd0:  frame_c = 48'h4000_0000_0095;
      8'd8:  frame_c = 48'h4800_0001_AA87;
      8'd9:  frame_c = 48'h4900_0000_00FF;
      8'd13: begin
        allowed_c = ALLOW_WRITE;
        frame_c = 48'h4D00_0000_00FF;
      end
      8'd24: begin
        allowed_c = ALLOW_WRITE && armed_q && (lba_q != 32'd0);
        frame_c = {8'h58, lba_q, 8'hFF};
      end
      8'd17: frame_c = {8'h51, lba_q, 8'hFF};
      8'd41: frame_c = 48'h6940_0000_00FF;
      8'd55: frame_c = 48'h7700_0000_00FF;
      8'd58: frame_c = 48'h7A00_0000_00FF;
      default: allowed_c = 1'b0;
    endcase
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      sd_clk_o <= 1'b0;
      sd_cs_no <= 1'b1;
      shift_q <= '1;
      rx_q <= '1;
      miso_q <= 2'b11;
      lba_q <= '0;
      armed_q <= 1'b0;
      tx_left_q <= '0;
      bits_q <= '0;
      divider_q <= '0;
    end else begin
      miso_q <= {miso_q[0], sd_miso_i};
      if (busy_c) begin
        if (divider_q == 6'd35) begin
          divider_q <= '0;
          sd_clk_o <= !sd_clk_o;
          if (!sd_clk_o) begin
            rx_q <= {rx_q[6:0], miso_q[1]};
          end else begin
            shift_q <= {shift_q[46:0], 1'b1};
            bits_q <= bits_q - 6'd1;
          end
        end else begin
          divider_q <= divider_q + 6'd1;
        end
      end else if (wr_i) begin
        armed_q <= ALLOW_WRITE && sd_cs_no && (addr_i == 3'd7) && (data_i == 8'hA5);
        case (addr_i)
          3'd0: begin
            // Require deselection between packets. FF releases CS and clocks 8 ones.
            if (data_i == 8'hFF) begin
              tx_left_q <= '0;
              sd_cs_no <= 1'b1;
              bits_q <= 6'd8;
            end else if (allowed_c && sd_cs_no) begin
              sd_cs_no <= 1'b0;
              shift_q <= frame_c;
              tx_left_q <= (data_i == 8'd24) ? 10'd515 : 10'd0;
              bits_q <= 6'd48;
            end
          end
          3'd1: bits_q <= 6'd8;
          3'd2: lba_q[7:0] <= data_i;
          3'd3: lba_q[15:8] <= data_i;
          3'd4: lba_q[23:16] <= data_i;
          3'd5: lba_q[31:24] <= data_i;
          // Exactly one start token, 512 data bytes and two CRC bytes.
          3'd6: begin
            if (ALLOW_WRITE && (tx_left_q != 10'd0) &&
                ((tx_left_q != 10'd515) || (data_i == 8'hFE))) begin
              shift_q <= {data_i, 40'hFF_FFFF_FFFF};
              bits_q <= 6'd8;
              tx_left_q <= tx_left_q - 10'd1;
            end
          end
          default: begin end
        endcase
      end
    end
  end
endmodule : xilian32_sd_spi
`endif
