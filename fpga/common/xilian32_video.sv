// Single 27 MHz pixel/system clock. 480p, centered 640x480 canvas.
// 3D0: mode (0 terminal, 1 pixels, 2 rewind, 3 clear terminal).
// 3D1: sequential RGB332 writes, wrapping after 19200 pixels.
module xilian32_video (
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
  logic [6:0] text_ram [0:4095];
  logic [7:0] color_q;
  logic [6:0] char_q;
  logic [2:0] gx_q, gy_q;
  logic [4:0] glyph;
  logic used_q, inside_q, cursor_q;
  logic [5:0] blink_q;
  logic [9:0] u;
  logic [4:0] scan_row, physical_row;
  logic [14:0] addr;
  logic canvas, put, newline, clear_text, tx;
  assign canvas = x_q >= 10'd40 && x_q < 10'd680 && y_q < 10'd480;
  assign u = canvas ? x_q - 10'd40 : 10'd0;
  assign scan_row = first_q + y_q[8:4];
  assign physical_row = first_q + row_q;
  assign addr = canvas ? ({8'd0,y_q[8:2]} * 15'd160 + {7'd0,u[9:2]}) : 15'd0;
  assign status_o = {6'b101100,full_q,pixels_q};
  assign tx = wr_i && port_i == 16'h03F8 && !dlab_q;
  assign put = tx && data_i >= 8'd32 && data_i <= 8'd126;
  assign newline = (tx && data_i == 8'd10) || (put && col_q == 7'd79);
  assign clear_text = (wr_i && port_i == 16'h03D0 && data_i == 8'd3) ||
                      (tx && data_i == 8'd12);

  // Row lengths invalidate stale RAM after reset, line wrap and scroll.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      dlab_q <= 1'b0;
      ptr_q <= 15'd0;
      full_q <= 1'b0;
      pixels_q <= 1'b0;
    end else if (wr_i) begin
      case (port_i)
        16'h03FB: dlab_q <= data_i[7];
        16'h03D0: begin
          if (data_i == 8'd0) pixels_q <= 1'b0;
          if (data_i == 8'd1 && full_q) pixels_q <= 1'b1;
          if (data_i == 8'd2) ptr_q <= 15'd0;
        end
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
    if (put) text_ram[{physical_row,col_q}] <= data_i[6:0];
    if (wr_i && port_i == 16'h03D1) frame[ptr_q] <= data_i;
    char_q <= text_ram[{scan_row,u[9:3]}];
    color_q <= frame[addr];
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
      de_o <= x_q < 10'd720 && y_q < 10'd480;
      hs_o <= !(x_q >= 10'd736 && x_q < 10'd798);
      vs_o <= !(y_q >= 10'd489 && y_q < 10'd495);
      inside_q <= canvas;
      used_q <= u[9:3] < length_q[scan_row];
      cursor_q <= !blink_q[5] && y_q[8:4] == row_q && u[9:3] == col_q;
      gx_q <= u[2:0];
      gy_q <= y_q[3:1];
    end
  end
  xilian32_font u_font (.char_i(char_q), .row_i(gy_q), .dots_o(glyph));
  always_comb begin
    rgb_o = 24'd0;
    if (inside_q) begin
      if (pixels_q)
        rgb_o = {color_q[7:5],color_q[7:5],color_q[7:6],
                 color_q[4:2],color_q[4:2],color_q[4:3],{4{color_q[1:0]}}};
      else if (cursor_q && gy_q == 3'd7) rgb_o = 24'h42E8FF;
      else if (used_q && gx_q >= 3'd1 && gx_q <= 3'd5 && glyph[3'd5-gx_q])
        rgb_o = 24'hDAF6FF;
      else rgb_o = 24'h081425;
    end
  end
endmodule : xilian32_video
