// Unified SDRAM board profile with ROM serial monitor.
`ifndef XILIAN32_TN20_LOADER_SV
`define XILIAN32_TN20_LOADER_SV
module xilian32_tn20_loader (
`ifdef XILIAN32_FLASH_READER
  input  logic flash_miso_i,
  output logic flash_cs_no, flash_mosi_o, flash_clk_o,
`endif
`ifdef XILIAN32_VIDEO
`ifdef XILIAN32_HD
  input  logic pixel_clk_i,
`endif
  output logic [23:0] rgb_o,
  output logic de_o, hs_o, vs_o,
`endif
`ifdef XILIAN32_SD
  input  logic sd_miso_i,
  output logic sd_cs_no,
  output logic sd_mosi_o,
  output logic sd_clk_o,
`endif
`ifdef XILIAN32_UART2
  input  logic uart2_rxd_i,
  output logic uart2_txd_o,
`endif
  input  logic clk_i,
  input  logic        rst_i,
  input  logic        uart_rxd_i,
  output logic        uart_txd_o,
  output logic        led_no,
  output logic        O_sdram_clk,
  output logic        O_sdram_cke,
  output logic        O_sdram_cs_n,
  output logic        O_sdram_ras_n,
  output logic        O_sdram_cas_n,
  output logic        O_sdram_wen_n,
  output logic [10:0] O_sdram_addr,
  output logic [1:0]  O_sdram_ba,
  output logic [3:0]  O_sdram_dqm,
  inout  tri   [31:0] IO_sdram_dq
);
  xilian32_tn20_sdram #(.UNIFIED(1'b1)) u_board (.*);
endmodule : xilian32_tn20_loader
`endif
