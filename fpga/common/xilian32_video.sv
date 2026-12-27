// 27 MHz C2 renderer. Either 480p scanout or 640-clock row bursts for the HD scaler.
// Legacy COM1 mirror or software-owned 80x30 color text. Port map: docs/video.md.
// Blanking slots provide CPU readback without adding a RAM port.
module xilian32_video #(
  parameter bit LINE_MODE = 1'b0
) (
  input  logic line_start_i,
  input  logic [7:0] line_i,
  input  logic clk_i, rst_ni, wr_i,
  input  logic [15:0] port_i,
  input  logic [7:0] data_i,
  output logic [7:0] status_o,
  output logic [23:0] rgb_o,
  output logic de_o, hs_o, vs_o
);
  logic [9:0] x_q, y_q;
  logic [4:0] first_q, row_q;
  logic [6:0] col_q;
  logic [6:0] length_q [0:31];
  logic dlab_q, pixels_q, full_q;
  logic [14:0] ptr_q;
  logic [7:0] frame [0:19199];
  logic [14:0] text_ram [0:4095];
  logic [7:0] attr_q, low_q, pixel_sample_q;
  logic [14:0] cell_q, cell_sample_q;
  logic [4:0] fill_row_q, fill_physical;
  logic [6:0] fill_col_q;
  logic direct_q, show_q, fill_q, fetched_q, sampled_q;
  logic command, restore, start_direct, scroll, store, video_write;
  logic [7:0] ink;
  logic [14:0] seek;
  logic [7:0] color_q;
  logic [2:0] gx_q, gy_q;
  logic [4:0] glyph;
  logic used_q, inside_q, cursor_q;
  logic [5:0] blink_q;
  logic [9:0] u;
  logic [4:0] scan_row, physical_row;
  logic [14:0] addr;
  logic canvas, put, newline, clear_text, tx;
  logic [8:1] v;
  // Each pair of original scanlines has identical glyph and pixel addresses.
  // In burst mode latch the requested row, leaving both read ports available
  // to the CPU between bursts. Keep the original free-running blink timebase.
  if (LINE_MODE) begin : g_burst
    logic [9:0] col;
    logic [7:0] line;
    always_ff @(posedge clk_i or negedge rst_ni) begin
      if (!rst_ni) begin
        col <= 10'd640;
        line <= 8'd0;
      end else if (line_start_i) begin
        col <= 10'd0;
        line <= line_i;
      end else if (col < 10'd640) col <= col + 10'd1;
    end
    assign canvas = col < 10'd640;
    assign u = col;
    assign v = line;
  end else begin : g_480
    logic unused_c;
    assign unused_c = &{1'b0,line_i,line_start_i};
    assign canvas = x_q >= 10'd40 && x_q < 10'd680 && y_q < 10'd480;
    assign u = canvas ? x_q - 10'd40 : 10'd0;
    assign v = y_q[8:1];
  end
  assign scan_row = first_q + v[8:4];
  assign physical_row = first_q + row_q;
  assign addr = canvas ? ({8'd0,v[8:2]} * 15'd160 + {7'd0,u[9:2]}) : 15'd0;
  assign video_write = wr_i && port_i[15:4] == 12'h03D;
  assign command = wr_i && port_i == 16'h03D0;
  assign restore = command && data_i == 8'd5;
  assign start_direct = command && data_i == 8'd4;
  assign scroll = command && data_i == 8'd8 && direct_q && !fill_q;
  assign tx = wr_i && port_i == 16'h03F8 && !dlab_q && !direct_q;
  assign put = tx && data_i >= 8'd32 && data_i <= 8'd126;
  assign store = wr_i && port_i == 16'h03D2 && direct_q && !fill_q &&
                 data_i >= 8'd32 && data_i <= 8'd126;
  assign newline = (tx && data_i == 8'd10) || (put && col_q == 7'd79);
  assign clear_text = (command && data_i == 8'd3) || (tx && data_i == 8'd12) ||
                      start_direct || restore;
  assign fill_physical = first_q + fill_row_q;
  assign seek = {data_i[6:0],low_q};
  assign ink = direct_q ? attr_q : 8'h07;

  always_comb begin
    status_o = 8'hFF;
    case (port_i)
      16'h03D0: status_o = {6'b101100,full_q,pixels_q};
      16'h03D2: status_o = 8'hC2;
      16'h03D3: status_o = {1'b0,col_q};
      16'h03D4: status_o = {3'd0,row_q};
      16'h03D5: status_o = attr_q;
      16'h03D6: status_o = ptr_q[7:0];
      16'h03D7: status_o = {1'b0,ptr_q[14:8]};
      16'h03D8: status_o = {4'd0,sampled_q,fill_q,show_q,direct_q};
      16'h03D9: status_o = sampled_q && direct_q ? {1'b0,cell_sample_q[6:0]} : 8'd0;
      16'h03DA: status_o = sampled_q && direct_q ? cell_sample_q[14:7] : 8'd0;
      16'h03DB: status_o = sampled_q && full_q ? pixel_sample_q : 8'd0;
      default: begin end
    endcase
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      dlab_q <= 1'b0;
      low_q <= 8'd0;
      ptr_q <= 15'd0;
      full_q <= 1'b0;
      pixels_q <= 1'b0;
    end else if (wr_i) begin
      case (port_i)
        16'h03FB: dlab_q <= data_i[7];
        16'h03D0: begin
          if (data_i == 8'd0 || restore || start_direct) pixels_q <= 1'b0;
          if (data_i == 8'd1 && full_q) pixels_q <= 1'b1;
          if (data_i == 8'd2) ptr_q <= 15'd0;
        end
        16'h03D6: low_q <= data_i;
        // No seek before the initial linear fill: every visible byte must be valid.
        16'h03D7: if (full_q && !data_i[7] && seek < 15'd19200) ptr_q <= seek;
        16'h03D1: begin
          if (ptr_q == 15'd19199) begin
            ptr_q <= 15'd0;
            full_q <= 1'b1;
          end else ptr_q <= ptr_q + 15'd1;
        end
        default: begin end
      endcase
    end
  end
  // One write per clock, including the 2400-cell clear and 80-cell scroll.
  // The driver polls fill_q before issuing another direct command.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      direct_q <= 1'b0;
      show_q <= 1'b1;
      attr_q <= 8'h07;
      fill_q <= 1'b0;
      fill_row_q <= 5'd0;
      fill_col_q <= 7'd0;
    end else begin
      if (start_direct || restore) begin
        direct_q <= start_direct;
        show_q <= 1'b1;
        attr_q <= 8'h07;
      end else if (direct_q && !fill_q) begin
        if (wr_i && port_i == 16'h03D5) attr_q <= data_i;
        if (command && data_i == 8'd6) show_q <= 1'b0;
        if (command && data_i == 8'd7) show_q <= 1'b1;
      end
      if (clear_text || scroll) begin
        fill_q <= start_direct || (direct_q && !restore);
        fill_row_q <= scroll ? 5'd29 : 5'd0;
        fill_col_q <= 7'd0;
      end else if (fill_q) begin
        if (fill_col_q == 7'd79) begin
          fill_col_q <= 7'd0;
          if (fill_row_q == 5'd29) fill_q <= 1'b0;
          else fill_row_q <= fill_row_q + 5'd1;
        end else fill_col_q <= fill_col_q + 7'd1;
      end
    end
  end

  // In mirror mode row lengths invalidate stale RAM after reset and scroll.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      first_q <= 5'd0;
      row_q <= 5'd0;
      col_q <= 7'd0;
      for (int i = 0; i < 32; i++) length_q[i] <= 7'd0;
    end else if (clear_text) begin
      first_q <= 5'd0;
      row_q <= 5'd0;
      col_q <= 7'd0;
      for (int i = 0; i < 32; i++) length_q[i] <= 7'd0;
    end else if (direct_q) begin
      if (scroll) begin
        col_q <= 7'd0;
        row_q <= 5'd29;
        first_q <= first_q + 5'd1;
      end else if (wr_i && !fill_q) begin
        if (port_i == 16'h03D3 && data_i < 8'd80) col_q <= data_i[6:0];
        if (port_i == 16'h03D4 && data_i < 8'd30) row_q <= data_i[4:0];
        if (store && col_q < 7'd79) col_q <= col_q + 7'd1;
      end
    end else begin
      if (put && col_q >= length_q[physical_row])
        length_q[physical_row] <= col_q + 7'd1;
      if (newline) begin
        col_q <= 7'd0;
        length_q[physical_row + 5'd1] <= 7'd0;
        if (row_q == 5'd29) first_q <= first_q + 5'd1;
        else row_q <= row_q + 5'd1;
      end else if (put) col_q <= col_q + 7'd1;
      else if (tx && data_i == 8'd13) col_q <= 7'd0;
      else if (tx && data_i == 8'd8 && col_q != 7'd0) col_q <= col_q - 7'd1;
    end
  end
  always_ff @(posedge clk_i) begin
    if (fill_q || put || store)
      text_ram[fill_q ? {fill_physical,fill_col_q} : {physical_row,col_q}] <=
        {ink,fill_q ? 7'd32 : data_i[6:0]};
    if (wr_i && port_i == 16'h03D1) frame[ptr_q] <= data_i;
    cell_q <= text_ram[canvas ? {scan_row,u[9:3]} : {physical_row,col_q}];
    color_q <= frame[canvas ? addr : ptr_q];
    if (fetched_q) begin
      cell_sample_q <= cell_q;
      pixel_sample_q <= color_q;
    end
  end
  // Invalidate both pipeline stages on writes, including a write coincident
  // with the last blank pixel. Wait for a fresh synchronous read to finish.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      fetched_q <= 1'b0;
      sampled_q <= 1'b0;
    end else if (video_write || fill_q) begin
      fetched_q <= 1'b0;
      sampled_q <= 1'b0;
    end else begin
      fetched_q <= !canvas;
      if (fetched_q) sampled_q <= 1'b1;
    end
  end
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      x_q <= 10'd0;
      y_q <= 10'd0;
      blink_q <= 6'd0;
      hs_o <= 1'b1;
      vs_o <= 1'b1;
      de_o <= 1'b0;
      inside_q <= 1'b0;
      used_q <= 1'b0;
      cursor_q <= 1'b0;
      gx_q <= 3'd0;
      gy_q <= 3'd0;
    end else begin
      if (x_q == 10'd857) begin
        x_q <= 10'd0;
        if (y_q == 10'd524) begin
          y_q <= 10'd0;
          blink_q <= blink_q + 6'd1;
        end else y_q <= y_q + 10'd1;
      end else x_q <= x_q + 10'd1;
      de_o <= LINE_MODE ? canvas : (x_q < 10'd720 && y_q < 10'd480);
      hs_o <= !(x_q >= 10'd736 && x_q < 10'd798);
      vs_o <= !(y_q >= 10'd489 && y_q < 10'd495);
      inside_q <= canvas;
      used_q <= direct_q ? !fill_q : u[9:3] < length_q[scan_row];
      cursor_q <= show_q && !fill_q && !blink_q[5] && v[8:4] == row_q && u[9:3] == col_q;
      gx_q <= u[2:0];
      gy_q <= v[3:1];
    end
  end
  // ANSI color order, bright variants in entries 8..15.
  function automatic logic [23:0] palette(input logic [3:0] index);
    case (index)
      4'd0:  palette = 24'h081425;
      4'd1:  palette = 24'hC03945;
      4'd2:  palette = 24'h38B878;
      4'd3:  palette = 24'hDAA520;
      4'd4:  palette = 24'h4068CD;
      4'd5:  palette = 24'hAA50BF;
      4'd6:  palette = 24'h22ABBC;
      4'd7:  palette = 24'hDAF6FF;
      4'd8:  palette = 24'h66788C;
      4'd9:  palette = 24'hFF6978;
      4'd10: palette = 24'h72F0A0;
      4'd11: palette = 24'hFFE277;
      4'd12: palette = 24'h78ADFF;
      4'd13: palette = 24'hF497FF;
      4'd14: palette = 24'h42E8FF;
      default: palette = 24'hFFFFFF;
    endcase
  endfunction

  xilian32_font u_font (.char_i(cell_q[6:0]), .row_i(gy_q), .dots_o(glyph));
  always_comb begin
    rgb_o = 24'd0;
    if (inside_q) begin
      if (pixels_q)
        rgb_o = {color_q[7:5],color_q[7:5],color_q[7:6],
                 color_q[4:2],color_q[4:2],color_q[4:3],{4{color_q[1:0]}}};
      else if (cursor_q && gy_q == 3'd7) rgb_o = 24'h42E8FF;
      else if (used_q && gx_q >= 3'd1 && gx_q <= 3'd5 && glyph[3'd5-gx_q])
        rgb_o = palette(cell_q[10:7]);
      else if (used_q) rgb_o = palette(cell_q[14:11]);
      else rgb_o = 24'h081425;
    end
  end
endmodule : xilian32_video
