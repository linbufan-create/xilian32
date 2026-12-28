// GW2AR-LV18QN88C8/I7 embedded SDRAM pad names are fixed by Gowin.
// Forward an inverted 27 MHz clock. DQ is driven only for a write command.
`ifndef XILIAN32_TN20_SDRAM_SV
`define XILIAN32_TN20_SDRAM_SV
module xilian32_tn20_sdram #(
  parameter bit UNIFIED = 1'b0
) (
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
  logic rst_n, req, we, done, drive, init_done;
  logic [22:0] addr;
  logic [7:0] rdata, wdata;
  logic [31:0] dq;
  logic cpu_led_n;

  xilian32_tn20_system #(.EXTERNAL_RAM(1'b1), .UNIFIED(UNIFIED)) u_system (
    .clk_i(clk_i), .rst_i(rst_i), .uart_rxd_i(uart_rxd_i), .uart_txd_o(uart_txd_o),
`ifdef XILIAN32_UART2
    .uart2_rxd_i(uart2_rxd_i), .uart2_txd_o(uart2_txd_o),
`endif
`ifdef XILIAN32_SD
`ifdef XILIAN32_FLASH_READER
    .flash_miso_i(flash_miso_i), .flash_cs_no(flash_cs_no),
    .flash_mosi_o(flash_mosi_o), .flash_clk_o(flash_clk_o),
`endif
    .sd_miso_i(sd_miso_i), .sd_cs_no(sd_cs_no), .sd_mosi_o(sd_mosi_o), .sd_clk_o(sd_clk_o),
`endif
`ifdef XILIAN32_VIDEO
`ifdef XILIAN32_HD
    .pixel_clk_i(pixel_clk_i),
`endif
    .rgb_o(rgb_o), .de_o(de_o), .hs_o(hs_o), .vs_o(vs_o),
`endif
    .led_no(cpu_led_n), .mem_rst_no(rst_n), .mem_req_o(req), .mem_we_o(we),
    .mem_addr_o(addr), .mem_wdata_o(wdata), .mem_done_i(done), .mem_rdata_i(rdata)
  );
  assign led_no = !init_done || cpu_led_n;
  assign O_sdram_clk = !clk_i;
  assign O_sdram_cke = 1'b1;
  assign IO_sdram_dq = drive ? dq : 32'bz;
  xilian32_sdram u_mem (
    .clk_i(clk_i), .rst_ni(rst_n), .req_i(req), .we_i(we), .addr_i(addr),
    .wdata_i(wdata), .done_o(done), .rdata_o(rdata), .init_o(init_done),
    .cmd_o({O_sdram_cs_n, O_sdram_ras_n, O_sdram_cas_n, O_sdram_wen_n}),
    .addr_o(O_sdram_addr), .bank_o(O_sdram_ba), .dqm_o(O_sdram_dqm),
    .drive_o(drive), .dq_o(dq), .dq_i(IO_sdram_dq)
  );
endmodule : xilian32_tn20_sdram
`endif
