// Tang Nano 20K. 27 MHz SoC, optional separate HD pixel clock. KEY1 resets both.
// BASE_ROM selects the unchanged repository boot ROM for compatibility tests.
// COM1 uses the released UART. Port 80h drives a single active-low status LED.
`ifndef XILIAN32_TN20_SYSTEM_SV
`define XILIAN32_TN20_SYSTEM_SV
module xilian32_tn20_system #(
  parameter bit BASE_ROM = 1'b0,
  parameter bit EXTERNAL_RAM = 1'b0,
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
  input  logic rst_i,
  input  logic uart_rxd_i,
  output logic uart_txd_o,
  output logic       mem_rst_no,
  output logic       mem_req_o,
  output logic       mem_we_o,
  output logic [22:0] mem_addr_o,
  output logic [7:0] mem_wdata_o,
  input  logic       mem_done_i,
  input  logic [7:0] mem_rdata_i,
  output logic led_no
);
  logic reset_ni, sys_rst_ni;
  logic [6:0] reset_sync_q;
  logic [1:0] rx_sync_q;
  logic fetch, ready, valid, err;
  logic [31:0] addr, eax;
  logic [127:0] line_data;
  logic io_cs, io_we, uart_sel, irq, halted, fault;
  logic [15:0] io_port, ip;
  logic [7:0] io_out, io_in, uart_data;
  logic success_q, unused_c;

`ifdef XILIAN32_UART2
  logic uart2_sel;
  logic [7:0] uart2_data;
  logic uart2_irq;
`endif

  // The FPGA clears the reset synchronizer at configuration. KEY1 asserts
  // reset asynchronously. Release after eight oscillator edges.
  assign reset_ni = !rst_i;
  always_ff @(posedge clk_i or negedge reset_ni) begin
    if (!reset_ni) begin
      reset_sync_q <= 7'd0;
      sys_rst_ni <= 1'b0;
    end else begin
      reset_sync_q <= {reset_sync_q[5:0], 1'b1};
      sys_rst_ni <= reset_sync_q[6];
    end
  end
  always_ff @(posedge clk_i or negedge sys_rst_ni) begin
    if (!sys_rst_ni) begin
      rx_sync_q <= 2'b11;
      success_q <= 1'b0;
    end else begin
      rx_sync_q <= {rx_sync_q[0], uart_rxd_i};
      if (io_cs && io_we && (io_port == 16'h0080)) success_q <= (io_out == 8'd1);
    end
  end

`ifdef XILIAN32_VIDEO
  logic [7:0] video_status;
  logic [7:0] c2_status;
`ifdef XILIAN32_HD
  localparam logic [1:0] HD_MODE = `XILIAN32_HD;
  logic underflow;
  (* ASYNC_REG = "TRUE" *) logic [1:0] underflow_sync_q;
  always_ff @(posedge clk_i or negedge sys_rst_ni) begin
    if (!sys_rst_ni) underflow_sync_q <= 2'b00;
    else underflow_sync_q <= {underflow_sync_q[0],underflow};
  end
  assign video_status = (io_port == 16'h03DC) ?
                        {5'b11010,underflow_sync_q[1],HD_MODE} : c2_status;
`ifdef XILIAN32_WIDE
  localparam bit WIDE_DESKTOP = 1'b1;
`else
  localparam bit WIDE_DESKTOP = 1'b0;
`endif
  xilian32_video_hd #(.HD_MODE(`XILIAN32_HD), .WIDE_DESKTOP(WIDE_DESKTOP)) u_video (
    .pixel_clk_i(pixel_clk_i), .underflow_o(underflow), .rst_ni(!rst_i),
`else
  assign video_status = c2_status;
  xilian32_video u_video (
    .line_start_i(1'b0), .line_i(8'd0), .rst_ni(sys_rst_ni),
`endif
    .clk_i(clk_i), .wr_i(io_cs && io_we),
    .port_i(io_port), .data_i(io_out), .status_o(c2_status),
    .rgb_o(rgb_o), .de_o(de_o), .hs_o(hs_o), .vs_o(vs_o)
  );
`endif
`ifdef XILIAN32_FLASH_READER
  logic [7:0] flash_data;
  logic flash_sel;
  assign flash_sel = io_port[15:1] == 15'h004E;
`ifdef XILIAN32_DESKTOP_SLOT
  localparam bit DESKTOP_SLOT = 1'b1;
`else
  localparam bit DESKTOP_SLOT = 1'b0;
`endif
`ifdef XILIAN32_SLOT_INSTALLER
  xilian32_slot_installer #(
    .UPPER_ONLY(`XILIAN32_SLOT_INSTALLER), .DESKTOP_SLOT(DESKTOP_SLOT)
  ) u_flash (
`else
  xilian32_flash_reader #(.DESKTOP_SLOT(DESKTOP_SLOT)) u_flash (
`endif
    .clk_i(clk_i), .rst_ni(sys_rst_ni), .cs_i(io_cs && flash_sel), .we_i(io_we),
    .data_port_i(io_port[0]), .wdata_i(io_out), .rdata_o(flash_data),
    .flash_miso_i(flash_miso_i), .flash_cs_no(flash_cs_no),
    .flash_mosi_o(flash_mosi_o), .flash_clk_o(flash_clk_o)
  );
`endif
  assign mem_rst_no = sys_rst_ni;
  xilian32_compact #(
`ifdef XILIAN32_REG_BITOPS
    .REG_BITOPS(1'b1),
`endif
`ifdef XILIAN32_GS_TLS
    .GS_TLS(1'b1),
`endif
    .EXTERNAL_RAM(EXTERNAL_RAM), .UNIFIED(UNIFIED)
  ) u_cpu (
    .mem_req_o(mem_req_o), .mem_we_o(mem_we_o), .mem_addr_o(mem_addr_o),
    .mem_wdata_o(mem_wdata_o), .mem_done_i(mem_done_i), .mem_rdata_i(mem_rdata_i),
    .clk_i(clk_i), .rst_ni(sys_rst_ni), .fetch_o(fetch), .addr_o(addr),
    .ready_i(ready), .valid_i(valid), .line_i(line_data), .err_i(err),
    .io_cs_o(io_cs), .io_we_o(io_we), .io_port_o(io_port), .io_data_o(io_out),
    // Capability byte for software that also runs on legacy bitstreams.
    .io_data_i(
`ifdef XILIAN32_UART2
               uart2_sel ? uart2_data :
`endif
`ifdef XILIAN32_FLASH_READER
               flash_sel ? flash_data :
`endif
`ifdef XILIAN32_VIDEO
               (io_port[15:4] == 12'h03D) ? video_status :
`endif
               (UNIFIED && EXTERNAL_RAM && (io_port == 16'h0099)) ? 8'h80 :
               (UNIFIED && EXTERNAL_RAM && (io_port == 16'h009A)) ? 8'h01 : io_in),
    .halted_o(halted), .fault_o(fault), .ip_o(ip), .eax_o(eax)
  );
  if (BASE_ROM) begin : g_base
    xilian32_boot_rom u_rom (
      .clk_i(clk_i), .rst_ni(sys_rst_ni), .imem_req_valid_i(fetch),
      .imem_req_addr_i(addr), .imem_req_ready_o(ready), .imem_rsp_valid_o(valid),
      .imem_rsp_data_o(line_data), .imem_rsp_err_o(err)
    );
  end else begin : g_board
    xilian32_tn20_rom u_rom (
      .clk_i(clk_i), .rst_ni(sys_rst_ni), .fetch_i(fetch), .addr_i(addr[15:4]),
      .ready_o(ready), .valid_o(valid), .line_o(line_data)
    );
    assign err = 1'b0;
  end
  assign uart_sel = (io_port[15:3] == 13'h007F);
`ifdef XILIAN32_SD
  logic sd_sel;
  logic [7:0] sd_data;
  assign sd_sel = io_port[15:3] == 13'h0012;
`ifdef XILIAN32_BOOT_IMAGE
  logic [7:0] boot_data;
  logic boot_sel;
  assign boot_sel = io_port == 16'h0098;
  xilian32_tn20_image u_image (
    .clk_i(clk_i), .rst_ni(sys_rst_ni), .read_i(io_cs && !io_we && boot_sel),
    .data_o(boot_data)
  );
  assign io_in = uart_sel ? uart_data : (sd_sel ? sd_data : (boot_sel ? boot_data : 8'hFF));
`else
  assign io_in = uart_sel ? uart_data : (sd_sel ? sd_data : 8'hFF);
`endif
`ifdef XILIAN32_SD_WRITE
  xilian32_sd_spi #(.ALLOW_WRITE(1'b1)) u_sd (
`else
  xilian32_sd_spi u_sd (
`endif
    .clk_i(clk_i), .rst_ni(sys_rst_ni), .wr_i(io_cs && io_we && sd_sel),
    .addr_i(io_port[2:0]), .data_i(io_out), .data_o(sd_data),
    .sd_miso_i(sd_miso_i), .sd_cs_no(sd_cs_no), .sd_mosi_o(sd_mosi_o), .sd_clk_o(sd_clk_o)
  );
`else
  assign io_in = uart_sel ? uart_data : 8'hFF;
`endif
  xilian32_uart16550 u_uart (
    .clk_i(clk_i), .rst_ni(sys_rst_ni), .cs_i(io_cs && uart_sel), .we_i(io_we),
    .addr_i(io_port[2:0]), .wdata_i(io_out), .rdata_o(uart_data),
    .txd_o(uart_txd_o), .rxd_i(rx_sync_q[1]), .irq_o(irq)
  );
  assign led_no = fault || !(BASE_ROM ? (halted && (eax == 32'h5541_5254)) :
                                        (success_q && !halted));

`ifdef XILIAN32_UART2
  // COM2 uses the UART's internal two-stage RX synchronizer. Poll LSR.
  assign uart2_sel = (io_port[15:3] == 13'h005F);
  xilian32_uart16550 #(.DEFAULT_DIVISOR(15)) u_uart2 (
    .clk_i   (clk_i),
    .rst_ni  (sys_rst_ni),
    .cs_i    (io_cs && uart2_sel),
    .we_i    (io_we),
    .addr_i  (io_port[2:0]),
    .wdata_i (io_out),
    .rxd_i   (uart2_rxd_i),
    .rdata_o (uart2_data),
    .txd_o   (uart2_txd_o),
    .irq_o   (uart2_irq)
  );
`endif
  assign unused_c = &{1'b0,
`ifdef XILIAN32_UART2
                      uart2_irq,
`endif
                      irq, ip, addr, success_q};
endmodule : xilian32_tn20_system
`endif
