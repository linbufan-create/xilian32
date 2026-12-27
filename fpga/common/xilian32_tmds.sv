// One DVI-compatible TMDS lane. Send bit zero first.
module xilian32_tmds (
  input logic clk_i, rst_ni, de_i,
  input logic [7:0] data_i,
  input logic [1:0] ctl_i,
  output logic [9:0] code_o
);
  logic [8:0] q_m;
  logic [3:0] ones;
  logic signed [5:0] balance, rd_q;
  logic invert;
  always_comb begin
    q_m = 9'd0;
    ones = 4'd0;
    for (int i = 0; i < 8; i++) ones = ones + {3'd0,data_i[i]};
    q_m[8] = ones < 4'd4 || (ones == 4'd4 && data_i[0]);
    q_m[0] = data_i[0];
    for (int i = 1; i < 8; i++) q_m[i] = q_m[i-1] ^ data_i[i] ^ !q_m[8];
    balance = -6'sd8;
    for (int i = 0; i < 8; i++)
      if (q_m[i]) balance = balance + 6'sd2;
    invert = (rd_q == 6'sd0 || balance == 6'sd0) ? !q_m[8] :
             (rd_q[5] == balance[5]);
  end
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      code_o <= 10'b1101010100;
      rd_q <= 6'sd0;
    end else if (!de_i) begin
      rd_q <= 6'sd0;
      case (ctl_i)
        2'd1: code_o <= 10'b0010101011;
        2'd2: code_o <= 10'b0101010100;
        2'd3: code_o <= 10'b1010101011;
        default: code_o <= 10'b1101010100;
      endcase
    end else if (invert) begin
      code_o <= {1'b1,q_m[8],~q_m[7:0]};
      rd_q <= rd_q - balance + (q_m[8] ? 6'sd2 : 6'sd0);
    end else begin
      code_o <= {1'b0,q_m};
      rd_q <= rd_q + balance - (q_m[8] ? 6'sd0 : 6'sd2);
    end
  end
endmodule : xilian32_tmds
