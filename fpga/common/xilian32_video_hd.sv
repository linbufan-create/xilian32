// C2 line doubler/scaler. The CPU and the original RAM stay at 27 MHz.
// HD_MODE 1 = 720p60, 2 = 1080p30, both at 74.25 MHz with positive sync.
// Common asynchronous reset. Wait for two clk_i edges before accessing C2.
module xilian32_video_hd #(
  parameter int unsigned HD_MODE = 1,
  parameter bit WIDE_DESKTOP = 1'b0
) (
  input  logic clk_i, pixel_clk_i, rst_ni, wr_i,
  input  logic [15:0] port_i,
  input  logic [7:0] data_i,
  output logic [7:0] status_o,
  output logic [23:0] rgb_o,
  output logic de_o, hs_o, vs_o,
  output logic underflow_o
);
  localparam bit FHD = HD_MODE == 2;
  localparam logic [11:0] H_ACTIVE = FHD ? 12'd1920 : 12'd1280;
  localparam logic [11:0] H_SYNC   = FHD ? 12'd2008 : 12'd1390;
  localparam logic [11:0] H_END    = FHD ? 12'd2052 : 12'd1430;
  localparam logic [11:0] H_LAST   = FHD ? 12'd2199 : 12'd1649;
  localparam logic [10:0] V_ACTIVE = FHD ? 11'd1080 : 11'd720;
  localparam logic [10:0] V_SYNC   = FHD ? 11'd1084 : 11'd725;
  localparam logic [10:0] V_END    = FHD ? 11'd1089 : 11'd730;
  localparam logic [10:0] V_LAST   = FHD ? 11'd1124 : 11'd749;
  localparam logic [11:0] BORDER   = FHD ? 12'd240 : 12'd160;
  localparam logic [3:0] STEP      = FHD ? 4'd4 : 4'd2;
  localparam logic [3:0] WRAP      = FHD ? 4'd5 : 4'd1;

  logic [23:0] lines [0:2047];
  logic [23:0] source_rgb, sample_q;
  logic [7:0] c2_status;
  logic [9:0] write_col_q, read_col_q;
  logic [7:0] source_row_q, next_row, row_q;
  logic [11:0] x_q;
  logic [10:0] y_q;
  logic [3:0] frac_q;
  logic [2:0] repeat_q;
  logic first_q, step_q, done_q, writing_q, reading_q, valid_q, issued_q;
  logic first_seen_q, step_seen_q, new_frame, bank;
  logic start, ready, inside_q, canvas, emit, unused_hs, unused_vs;
  (* ASYNC_REG = "TRUE" *) logic [1:0] first_sync_q, step_sync_q, done_sync_q;
  (* ASYNC_REG = "TRUE" *) logic sys_meta_q, sys_rst_n;
  (* ASYNC_REG = "TRUE" *) logic release_meta_q, pixel_rst_n;

  always_ff @(posedge pixel_clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      release_meta_q <= 1'b0;
      pixel_rst_n <= 1'b0;
    end else begin
      release_meta_q <= 1'b1;
      pixel_rst_n <= release_meta_q;
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      sys_meta_q <= 1'b0;
      sys_rst_n <= 1'b0;
    end else begin
      sys_meta_q <= 1'b1;
      sys_rst_n <= sys_meta_q;
    end
  end

  // One outstanding request. Toggle exactly one control per transaction:
  // first = restart at row 0, step = advance one. Only the toggles cross
  // clock domains. The source counts its own rows, no bundled address bus.
  assign bank = first_q ^ step_q;
  assign new_frame = first_sync_q[1] != first_seen_q;
  assign start = new_frame || (step_sync_q[1] != step_seen_q);
  assign next_row = new_frame ? 8'd0 : source_row_q + 8'd1;
  xilian32_video #(.LINE_MODE(1'b1)) u_render (
    .clk_i(clk_i), .rst_ni(sys_rst_n), .wr_i(wr_i), .port_i(port_i),
    .data_i(data_i), .status_o(c2_status), .line_start_i(start), .line_i(next_row),
    .rgb_o(source_rgb), .de_o(emit), .hs_o(unused_hs), .vs_o(unused_vs)
  );
  always_ff @(posedge clk_i or negedge sys_rst_n) begin
    if (!sys_rst_n) begin
      first_sync_q <= 2'b00;
      step_sync_q <= 2'b00;
      first_seen_q <= 1'b0;
      step_seen_q <= 1'b0;
      source_row_q <= 8'd0;
      writing_q <= 1'b0;
      done_q <= 1'b0;
      write_col_q <= 10'd0;
    end else begin
      first_sync_q <= {first_sync_q[0],first_q};
      step_sync_q <= {step_sync_q[0],step_q};
      if (start) begin
        first_seen_q <= first_sync_q[1];
        step_seen_q <= step_sync_q[1];
        source_row_q <= next_row;
        writing_q <= !writing_q;
        write_col_q <= 10'd0;
      end else if (emit) begin
        write_col_q <= write_col_q + 10'd1;
        if (write_col_q == 10'd639) done_q <= writing_q;
      end
    end
  end

  // Simple dual-port RAM with independent clocks. A bank becomes readable
  // only after its last write and two pixel-clock synchronizer stages.
  always_ff @(posedge clk_i) begin
    if (emit) lines[{writing_q,write_col_q}] <= source_rgb;
  end
  always_ff @(posedge pixel_clk_i) begin
    if (canvas && valid_q) sample_q <= lines[{reading_q,read_col_q}];
  end
  assign canvas = x_q >= BORDER && x_q < H_ACTIVE - BORDER && y_q < V_ACTIVE;
  assign ready = done_sync_q[1] == bank;
  if (WIDE_DESKTOP && FHD) begin : g_wide
    logic [7:0] wide_status;
    logic [23:0] wide_rgb;
    logic active;
    xilian32_video_wide u_wide (
      .clk_i(clk_i), .rst_ni(sys_rst_n), .pixel_clk_i(pixel_clk_i), .pixel_rst_ni(pixel_rst_n),
      .wr_i(wr_i), .port_i(port_i), .data_i(data_i), .x_i(x_q), .y_i(y_q),
      .status_o(wide_status), .active_o(active), .rgb_o(wide_rgb)
    );
    assign status_o = port_i == 16'h03DD ? wide_status : c2_status;
    assign rgb_o = active ? wide_rgb : (inside_q ? sample_q : 24'd0);
  end else begin : g_c2
    assign status_o = c2_status;
    assign rgb_o = inside_q ? sample_q : 24'd0;
  end

  // Start in vertical blanking. Prefetch row zero three lines before active
  // video. At each new source row consume the reply and launch the next row.
  // On a missed deadline blank the remaining rows. Resynchronize on the
  // next first-row request after the outstanding write has completed.
  always_ff @(posedge pixel_clk_i or negedge pixel_rst_n) begin
    if (!pixel_rst_n) begin
      done_sync_q <= 2'b00;
      first_q <= 1'b0;
      step_q <= 1'b0;
      issued_q <= 1'b0;
      reading_q <= 1'b0;
      valid_q <= 1'b0;
      underflow_o <= 1'b0;
    end else begin
      done_sync_q <= {done_sync_q[0],done_q};
      if (x_q == 12'd0 && y_q == V_LAST - 11'd2 && ready) begin
        first_q <= !first_q;
        issued_q <= 1'b1;
      end else if (x_q == 12'd0 && y_q < V_ACTIVE && repeat_q == 3'd0) begin
        if (issued_q && ready) begin
          reading_q <= bank;
          valid_q <= 1'b1;
          if (row_q != 8'd239) step_q <= !step_q;
          else issued_q <= 1'b0;
        end else begin
          valid_q <= 1'b0;
          issued_q <= 1'b0;
          underflow_o <= 1'b1;
        end
      end
    end
  end

  // 640x240 source. Horizontal phase gives floor(x*2/3) or floor(x*4/9).
  // Repeat each source row 3 times or alternate 5 and 4 times. This gives
  // uniform 6x or 9x integer expansion of the 160x120 pixel plane.
  always_ff @(posedge pixel_clk_i or negedge pixel_rst_n) begin
    if (!pixel_rst_n) begin
      x_q <= 12'd0;
      y_q <= V_ACTIVE;
      row_q <= 8'd0;
      repeat_q <= 3'd0;
      read_col_q <= 10'd0;
      frac_q <= 4'd0;
      de_o <= 1'b0;
      hs_o <= 1'b0;
      vs_o <= 1'b0;
      inside_q <= 1'b0;
    end else begin
      if (x_q == H_LAST) begin
        x_q <= 12'd0;
        if (y_q == V_LAST) y_q <= 11'd0;
        else y_q <= y_q + 11'd1;
        if (y_q >= V_ACTIVE) begin
          repeat_q <= 3'd0;
          row_q <= 8'd0;
        end else if (repeat_q == (FHD ? (row_q[0] ? 3'd3 : 3'd4) : 3'd2)) begin
          repeat_q <= 3'd0;
          row_q <= row_q + 8'd1;
        end else repeat_q <= repeat_q + 3'd1;
      end else x_q <= x_q + 12'd1;
      if (!canvas) begin
        read_col_q <= 10'd0;
        frac_q <= 4'd0;
      end else if (frac_q >= WRAP) begin
        read_col_q <= read_col_q + 10'd1;
        frac_q <= frac_q - WRAP;
      end else frac_q <= frac_q + STEP;
      de_o <= x_q < H_ACTIVE && y_q < V_ACTIVE;
      hs_o <= x_q >= H_SYNC && x_q < H_END;
      vs_o <= y_q >= V_SYNC && y_q < V_END;
      inside_q <= canvas && valid_q;
    end
  end
endmodule : xilian32_video_hd
