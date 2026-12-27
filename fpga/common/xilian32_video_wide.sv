// 320x180 indexed plane for 1080p30. One synchronous RAM read per pixel.
// The common reset releases separately in the CPU and pixel clock domains.
// A single buffer permits tearing during live writes. Refill before first use.
module xilian32_video_wide (
  input  logic        clk_i,
  input  logic        rst_ni,
  input  logic        pixel_clk_i,
  input  logic        pixel_rst_ni,
  input  logic        wr_i,
  input  logic [15:0] port_i,
  input  logic [7:0]  data_i,
  input  logic [11:0] x_i,
  input  logic [10:0] y_i,
  output logic [7:0]  status_o,
  output logic        active_o,
  output logic [23:0] rgb_o
);
  //! 0. Local Declarations
  //! ---------------------

  localparam logic [14:0] LAST = 15'd28799;
  logic [7:0]  frame [0:28799];
  logic [14:0] ptr_q;
  logic [7:0]  low_q;
  logic [14:0] seek;
  logic        store;
  logic        full_q;
  logic        requested_q;
  (* ASYNC_REG = "TRUE" *) logic [1:0] wide_sync_q;
  logic [14:0] base_q;
  logic [14:0] addr_q;
  logic [3:0]  phase_q;
  logic [2:0]  repeat_q;
  logic [7:0]  pair_q;
  logic        right_q;
  logic        visible;
  logic        visible_q;
  logic [3:0]  index;

  //! 1. CPU Writes
  //! -------------

  assign seek = {data_i[6:0],low_q};
  assign store = wr_i && port_i == 16'h03DE;
  assign status_o = {6'b111000,full_q,requested_q};

  always_ff @(posedge clk_i) begin
    if (store) frame[ptr_q] <= data_i;
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      ptr_q <= 15'd0;
      low_q <= 8'd0;
      full_q <= 1'b0;
      requested_q <= 1'b0;
    end else if (store) begin
      if (ptr_q == LAST) begin
        ptr_q <= 15'd0;
        full_q <= 1'b1;
      end else ptr_q <= ptr_q + 15'd1;
    end else if (wr_i) begin
      case (port_i)
        16'h03D0: if (data_i == 8'd0 || data_i == 8'd1 || data_i == 8'd4 || data_i == 8'd5)
                    requested_q <= 1'b0;
        16'h03DD: begin
          if (data_i == 8'd0) requested_q <= 1'b0;
          if (data_i == 8'd1) requested_q <= full_q;
          if (data_i == 8'd2) ptr_q <= 15'd0;
          if (data_i[7] && full_q && seek <= LAST) ptr_q <= seek;
        end
        16'h03DF: low_q <= data_i;
        default: begin end
      endcase
    end
  end

  //! 2. Frame Selection And Scanout
  //! ------------------------------

  always_ff @(posedge pixel_clk_i or negedge pixel_rst_ni) begin
    if (!pixel_rst_ni) begin
      wide_sync_q <= 2'b00;
      active_o <= 1'b0;
    end else begin
      wide_sync_q <= {wide_sync_q[0],requested_q};
      if (x_i == 12'd0 && y_i == 11'd1124) active_o <= wide_sync_q[1];
    end
  end

  // Each byte covers twelve output columns. Replay the row six times.
  assign visible = active_o && x_i < 12'd1920 && y_i < 11'd1080;
  always_ff @(posedge pixel_clk_i) begin
    if (visible) pair_q <= frame[addr_q];
  end

  always_ff @(posedge pixel_clk_i or negedge pixel_rst_ni) begin
    if (!pixel_rst_ni) begin
      base_q <= 15'd0;
      addr_q <= 15'd0;
      phase_q <= 4'd0;
      repeat_q <= 3'd0;
      right_q <= 1'b0;
      visible_q <= 1'b0;
    end else begin
      visible_q <= visible;
      right_q <= phase_q >= 4'd6;
      if (y_i >= 11'd1080) begin
        base_q <= 15'd0;
        addr_q <= 15'd0;
        phase_q <= 4'd0;
        repeat_q <= 3'd0;
      end else if (x_i == 12'd1919) begin
        phase_q <= 4'd0;
        if (repeat_q == 3'd5) begin
          repeat_q <= 3'd0;
          base_q <= base_q + 15'd160;
          addr_q <= base_q + 15'd160;
        end else begin
          repeat_q <= repeat_q + 3'd1;
          addr_q <= base_q;
        end
      end else if (x_i < 12'd1920) begin
        if (phase_q == 4'd11) begin
          phase_q <= 4'd0;
          addr_q <= addr_q + 15'd1;
        end else phase_q <= phase_q + 4'd1;
      end
    end
  end

  //! 3. Cyrene Palette
  //! -----------------

  assign index = right_q ? pair_q[3:0] : pair_q[7:4];
  always_comb begin
    rgb_o = 24'd0;
    if (visible_q) begin
      case (index)
        4'd0:  rgb_o = 24'h151328;
        4'd1:  rgb_o = 24'h241F40;
        4'd2:  rgb_o = 24'h38315C;
        4'd3:  rgb_o = 24'h54467C;
        4'd4:  rgb_o = 24'h7761A5;
        4'd5:  rgb_o = 24'hA185C8;
        4'd6:  rgb_o = 24'hD4B0E5;
        4'd7:  rgb_o = 24'hF7C4DF;
        4'd8:  rgb_o = 24'hFF86B7;
        4'd9:  rgb_o = 24'hFFB580;
        4'd10: rgb_o = 24'hFFE4AC;
        4'd11: rgb_o = 24'h9BE9D8;
        4'd12: rgb_o = 24'h78B6E8;
        4'd13: rgb_o = 24'hB3C5EF;
        4'd14: rgb_o = 24'hE6DEFA;
        default: rgb_o = 24'hFFFAFF;
      endcase
    end
  end
endmodule : xilian32_video_wide
