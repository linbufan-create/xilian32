// Pipelined DVI-compatible TMDS lane. Send code_o[0] first.
// Edge          n        n+1      n+2      n+3
// Input         pixel A  pixel B  pixel C  pixel D
// Output        ctl 00   ctl 00   ctl 00   code A   (n is first edge after reset)
module xilian32_tmds_hd (
  input  logic       clk_i,
  input  logic       rst_ni,
  input  logic       de_i,
  input  logic [7:0] data_i,
  input  logic [1:0] ctl_i,
  output logic [9:0] code_o
);
  //! 0. Local Declarations
  //! ---------------------

  localparam logic [9:0] CTL_00 = 10'b1101010100;
  logic [2:0] de_q;
  logic [1:0] ctl_q;
  logic [1:0] ctl_q2;
  logic [1:0] ctl_q3;
  logic [7:0] parity_c;
  logic [7:0] parity_q;
  logic [3:0] ones_q;
  logic       use_xor;
  logic [8:0] transition_q;
  logic [8:0] transition_q2;
  logic signed [4:0] balance_q;
  logic signed [4:0] rd_q;
  logic              invert;

  function automatic logic [3:0] popcount(input logic [7:0] bits);
    logic [2:0] low;
    logic [2:0] high;
    low  = {2'b00,bits[0]} + {2'b00,bits[1]} + {2'b00,bits[2]} + {2'b00,bits[3]};
    high = {2'b00,bits[4]} + {2'b00,bits[5]} + {2'b00,bits[6]} + {2'b00,bits[7]};
    return {1'b0,low} + {1'b0,high};
  endfunction

  //! 1. Input Parity And Population
  //! ------------------------------

  for (genvar i = 0; i < 8; i++) begin : g_prefix
    assign parity_c[i] = ^data_i[i:0];
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      de_q <= 3'b000;
      ctl_q <= 2'b00;
      ctl_q2 <= 2'b00;
      ctl_q3 <= 2'b00;
      parity_q <= 8'd0;
      ones_q <= 4'd0;
    end else begin
      de_q <= {de_q[1:0],de_i};
      ctl_q <= ctl_i;
      ctl_q2 <= ctl_q;
      ctl_q3 <= ctl_q2;
      parity_q <= parity_c;
      ones_q <= popcount(data_i);
    end
  end

  //! 2. Transition Minimization
  //! --------------------------

  assign use_xor = ones_q < 4'd4 || (ones_q == 4'd4 && parity_q[0]);
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      transition_q <= 9'd0;
    end else begin
      transition_q[8] <= use_xor;
      // Repeated XNOR toggles the odd prefix parities only.
      transition_q[7:0] <= use_xor ? parity_q : parity_q ^ 8'hAA;
    end
  end

  //! 3. Half Disparity
  //! -----------------

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      transition_q2 <= 9'd0;
      balance_q <= 5'sd0;
    end else begin
      transition_q2 <= transition_q;
      balance_q <= $signed({1'b0,popcount(transition_q[7:0])}) - 5'sd4;
    end
  end

  //! 4. Disparity Feedback And Output
  //! --------------------------------

  assign invert = (rd_q == 5'sd0 || balance_q == 5'sd0) ? !transition_q2[8] :
                  (rd_q[4] == balance_q[4]);
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      code_o <= CTL_00;
      rd_q <= 5'sd0;
    end else if (!de_q[2]) begin
      rd_q <= 5'sd0;
      case (ctl_q3)
        2'd1: code_o <= 10'b0010101011;
        2'd2: code_o <= 10'b0101010100;
        2'd3: code_o <= 10'b1010101011;
        default: code_o <= CTL_00;
      endcase
    end else if (invert) begin
      code_o <= {1'b1,transition_q2[8],~transition_q2[7:0]};
      rd_q <= rd_q - balance_q + (transition_q2[8] ? 5'sd1 : 5'sd0);
    end else begin
      code_o <= {1'b0,transition_q2};
      rd_q <= rd_q + balance_q - (transition_q2[8] ? 5'sd0 : 5'sd1);
    end
  end
endmodule : xilian32_tmds_hd
