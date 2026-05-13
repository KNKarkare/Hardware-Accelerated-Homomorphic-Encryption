//ordered input ordered output

module ntt4point(
    input clk, rst,
    input [15:0] in0, in1, in2, in3,
    output reg [15:0] out0, out1, out2, out3
);
    localparam [15:0] q_val = 16'd7681;
    localparam [15:0] phi1 = 16'd1925;
    localparam [15:0] phi2 = 16'd3383;
    localparam [15:0] phi3 = 16'd6468;
    wire [15:0] s1_0, s1_1, s1_2, s1_3;
    wire [15:0] s2_0, s2_1, s2_2, s2_3;

    //first stage
    ctbf u0(.in_up(in0), .in_down(in2), .twf(phi2), .q(q_val), .out_up(s1_0), .out_down(s1_2));
    ctbf u1(.in_up(in1), .in_down(in3), .twf(phi2), .q(q_val), .out_up(s1_1), .out_down(s1_3));

    //second stage
    ctbf u2(.in_up(s1_0), .in_down(s1_1), .twf(phi1), .q(q_val), .out_up(s2_0), .out_down(s2_1));
    ctbf u3(.in_up(s1_2), .in_down(s1_3), .twf(phi3), .q(q_val), .out_up(s2_2), .out_down(s2_3));

    always @(posedge clk) begin
      if (rst) begin
        out0 <= 0;
        out1 <= 0;
        out2 <= 0;
        out3 <= 0;
      end else begin
        out0 <= s2_0;   
        out1 <= s2_2; //bit reversed order output
        out2 <= s2_1; //converting to normal order
        out3 <= s2_3; 
      end
    end  
endmodule

module ctbf(
  input [15:0] in_up, in_down, twf, q,
  output [15:0] out_up, out_down
);
  wire [15:0] temp;
  modmul mm(.a(in_down), .b(twf), .q(q), .y(temp));
  modadd ma(.a(in_up), .b(temp), .q(q), .y(out_up));
  modsub ms(.a(in_up), .b(temp), .q(q), .y(out_down)); 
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
    wire [15:0] aminusb;
    assign aminusb = a - b;
    assign y = (a >= b) ? aminusb : aminusb + q;
endmodule

module modmul(
    input [15:0] a, b, q,
    output [15:0] y
);
    wire [31:0] prod = a * b;

    // SAFE modular reduction (simulation friendly)
    wire [31:0] div  = prod / q;
    wire [31:0] mod  = prod - div * q;

    assign y = mod[15:0];
endmodule
