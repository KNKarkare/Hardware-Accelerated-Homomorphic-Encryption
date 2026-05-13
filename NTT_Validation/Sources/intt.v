//modified for ordered inputs ordered outputs

module intt4point(
    input clk, rst,
    input [15:0] in0, in1, in2, in3,
    output reg [15:0] out0, out1, out2, out3
);
    localparam [15:0] q_val = 16'd7681;
    localparam [15:0] phim1 = 16'd1213;
    localparam [15:0] phim2 = 16'd4298;
    localparam [15:0] phim3 = 16'd5756;
    wire [15:0] s1_0, s1_1, s1_2, s1_3;
    wire [15:0] s2_0, s2_1, s2_2, s2_3;

    //first stage
    gsbf u0(.in_up(in0), .in_down(in2), .twf(phim1), .q(q_val), .out_up(s1_0), .out_down(s1_1));//bit reversed
    gsbf u1(.in_up(in1), .in_down(in3), .twf(phim3), .q(q_val), .out_up(s1_2), .out_down(s1_3));//order output

    //second stage
    gsbf u2(.in_up(s1_0), .in_down(s1_2), .twf(phim2), .q(q_val), .out_up(s2_0), .out_down(s2_2));
    gsbf u3(.in_up(s1_1), .in_down(s1_3), .twf(phim2), .q(q_val), .out_up(s2_1), .out_down(s2_3));

    localparam [15:0] inv4 = 16'd5761;

    wire [15:0] y0_scaled, y1_scaled, y2_scaled, y3_scaled;

    modmul m0(.a(s2_0), .b(inv4), .q(q_val), .y(y0_scaled));
    modmul m1(.a(s2_1), .b(inv4), .q(q_val), .y(y1_scaled));
    modmul m2(.a(s2_2), .b(inv4), .q(q_val), .y(y2_scaled));
    modmul m3(.a(s2_3), .b(inv4), .q(q_val), .y(y3_scaled));
    
    always @(posedge clk) begin
      if (rst) begin
        out0 <= 0;
        out1 <= 0;
        out2 <= 0;
        out3 <= 0;
      end else begin
        out0 <= y0_scaled; //n_inv = 0.25
        out1 <= y1_scaled; //equivalent to div by 4
        out2 <= y2_scaled; //normal bit order output
        out3 <= y3_scaled; 
      end
    end
endmodule

module gsbf(
  input [15:0] in_up, in_down, twf, q,
  output [15:0] out_up, out_down
);
  wire [15:0] temp;
  modadd ma(.a(in_up), .b(in_down), .q(q), .y(out_up));
  modsub ms(.a(in_up), .b(in_down), .q(q), .y(temp));
  modmul mm(.a(temp), .b(twf), .q(q), .y(out_down));
endmodule

module modadd(
    input [15:0] a, b, q,
    output [15:0] y
);
    wire [16:0] sum;
    assign sum = a + b;
    assign y = (sum >= q) ? sum - q : sum;
endmodule

module modsub(
    input [15:0] a, b, q,
    output [15:0] y
);
    wire [16:0] qplusa;
    assign qplusa = q + a;
    assign y = (a >= b) ? (a - b) : (qplusa - b);
endmodule

module modmul(
    input [15:0] a, b, q,
    output [15:0] y
);
    wire [31:0] result;
    assign result = a * b;
    assign y = result - (result / q) * q;
endmodule
