// Tang Nano 20K only. The default profile shares a 27 MHz system/pixel clock.
// HD keeps the SoC on the oscillator and divides 371.25 MHz by 5 for video.
module xilian32_tn20_video (
`ifdef XILIAN32_FLASH_READER
  input  logic flash_miso_i,
  output logic flash_cs_no, flash_mosi_o, flash_clk_o,
`endif
`ifdef XILIAN32_UART2
  input  logic uart2_rxd_i,
  output logic uart2_txd_o,
`endif
  input logic clk_i, rst_i, uart_rxd_i, sd_miso_i,
  output logic uart_txd_o, led_no, sd_clk_o, sd_cs_no, sd_mosi_o,
  output logic O_sdram_clk, O_sdram_cke, O_sdram_cs_n, O_sdram_ras_n,
  output logic O_sdram_cas_n, O_sdram_wen_n,
  output logic [10:0] O_sdram_addr,
  output logic [1:0] O_sdram_ba,
  output logic [3:0] O_sdram_dqm,
  inout tri [31:0] IO_sdram_dq,
  output logic [3:0] video_p_o, video_n_o
);
  logic fast_clk, pixel_clk, locked;
  logic [23:0] rgb_o;
  logic de_o, hs_o, vs_o;
  logic [9:0] code [0:3];
  logic [3:0] serial;
  logic [3:0] release_q;
  logic rst_n;
  logic serializer_reset;
`ifdef XILIAN32_HD
  // Keep the 371.25 MHz net local to CLKDIV and OSER10. The divider
  // and the serializers share the PLL lock reset, independent of KEY1.
  assign serializer_reset = !locked;
`else
  logic [2:0] ser_release_q;
  assign serializer_reset = !ser_release_q[2];
  // Synchronize reset release to the serializer clock, independent of KEY1.
  always_ff @(posedge fast_clk or negedge locked) begin
    if (!locked) ser_release_q <= 3'd0;
    else ser_release_q <= {ser_release_q[1:0],1'b1};
  end
`endif
`ifdef XILIAN32_HD
  rPLL #(.FCLKIN("27"), .IDIV_SEL(3), .FBDIV_SEL(54), .ODIV_SEL(2),
`else
  rPLL #(.FCLKIN("27"), .IDIV_SEL(0), .FBDIV_SEL(4), .ODIV_SEL(4),
`endif
         .DEVICE("GW2AR-18C")) u_pll (
    .CLKIN(clk_i), .CLKOUT(fast_clk), .LOCK(locked), .CLKFB(1'b0),
    .RESET(1'b0), .RESET_P(1'b0), .FBDSEL(6'd0), .IDSEL(6'd0),
    .ODSEL(6'd0), .DUTYDA(4'd0), .PSDA(4'd0), .FDLY(4'd0)
  );
  CLKDIV #(.DIV_MODE("5")) u_div (
    .HCLKIN(fast_clk), .RESETN(locked), .CALIB(1'b0), .CLKOUT(pixel_clk)
  );
  assign rst_n = locked && !rst_i;
  always_ff @(posedge pixel_clk or negedge rst_n) begin
    if (!rst_n) release_q <= 4'd0;
    else release_q <= {release_q[2:0],1'b1};
  end
`ifdef XILIAN32_HD
  xilian32_tn20_loader u_loader (
    .clk_i(clk_i), .pixel_clk_i(pixel_clk), .rst_i(!rst_n), .*
  );
`else
  xilian32_tn20_loader u_loader (.clk_i(pixel_clk), .rst_i(!release_q[3]), .*);
`endif
  assign code[3] = 10'b0000011111;
  for (genvar i = 0; i < 4; i++) begin : g_lane
    if (i < 3) begin : g_data
`ifdef XILIAN32_HD
      xilian32_tmds_hd u_encode (
`else
      xilian32_tmds u_encode (
`endif
        .clk_i(pixel_clk), .rst_ni(release_q[3]), .de_i(de_o),
        .data_i(rgb_o[i*8+:8]), .ctl_i(i == 0 ? {vs_o,hs_o} : 2'b00), .code_o(code[i])
      );
    end
    OSER10 u_ser (
      .D0(code[i][0]), .D1(code[i][1]), .D2(code[i][2]), .D3(code[i][3]),
      .D4(code[i][4]), .D5(code[i][5]), .D6(code[i][6]), .D7(code[i][7]),
      .D8(code[i][8]), .D9(code[i][9]), .FCLK(fast_clk), .PCLK(pixel_clk),
      .RESET(serializer_reset), .Q(serial[i])
    );
    TLVDS_OBUF u_pad (.I(serial[i]), .O(video_p_o[i]), .OB(video_n_o[i]));
  end
endmodule : xilian32_tn20_video
