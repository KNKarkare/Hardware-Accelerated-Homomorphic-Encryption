`timescale 1ns / 1ps

module ntt_intt_tb;

reg clk, rst;
reg [15:0] in0, in1, in2, in3;

wire [15:0] n0,n1,n2,n3;   // NTT output
wire [15:0] r0,r1,r2,r3;   // INTT output

// Delay registers (for alignment)
reg [15:0] in0_d1, in1_d1, in2_d1, in3_d1;
reg [15:0] in0_d2, in1_d2, in2_d2, in3_d2;

// Counters
integer pass = 0;
integer fail = 0;

// Instantiate NTT
ntt4point ntt (
    .clk(clk), .rst(rst),
    .in0(in0), .in1(in1), .in2(in2), .in3(in3),
    .out0(n0), .out1(n1), .out2(n2), .out3(n3)
);

// Instantiate INTT
intt4point intt (
    .clk(clk), .rst(rst),
    .in0(n0), .in1(n1), .in2(n2), .in3(n3),
    .out0(r0), .out1(r1), .out2(r2), .out3(r3)
);

// Clock
always #5 clk = ~clk;

// Input delay pipeline
always @(posedge clk) begin
    in0_d1 <= in0;
    in1_d1 <= in1;
    in2_d1 <= in2;
    in3_d1 <= in3;

    in0_d2 <= in0_d1;
    in1_d2 <= in1_d1;
    in2_d2 <= in2_d1;
    in3_d2 <= in3_d1;
end

initial begin
    $dumpfile("ntt_intt.vcd");
    $dumpvars(0, ntt_intt_tb);

    clk = 0;
    rst = 1;
    in0 = 0; in1 = 0; in2 = 0; in3 = 0;

    #20;
    rst = 0;

    $display("--------------------------------------------------");
    $display("Cycle |        Inputs        |       Outputs      ");
    $display("--------------------------------------------------");

    repeat (100) begin
        // Apply new inputs
        in0 = $urandom_range(0, 7680);
        in1 = $urandom_range(0, 7680);
        in2 = $urandom_range(0, 7680);
        in3 = $urandom_range(0, 7680);

        @(posedge clk);

        // Print every cycle
        $display("%0t | %d %d %d %d | %d %d %d %d",
                 $time, in0, in1, in2, in3,
                 r0, r1, r2, r3);

        // Compare AFTER pipeline delay
        if (r0 == in0_d2 && r1 == in1_d2 &&
            r2 == in2_d2 && r3 == in3_d2) begin
            pass = pass + 1;
        end else begin
            fail = fail + 1;
            $display("❌ FAIL at time %0t", $time);
            $display("Expected: %d %d %d %d",
                      in0_d2, in1_d2, in2_d2, in3_d2);
            $display("Got     : %d %d %d %d",
                      r0, r1, r2, r3);
        end
    end

    $display("--------------------------------------------------");
    $display("PASS = %d", pass);
    $display("FAIL = %d", fail);
    $display("--------------------------------------------------");

    $finish;
end

endmodule