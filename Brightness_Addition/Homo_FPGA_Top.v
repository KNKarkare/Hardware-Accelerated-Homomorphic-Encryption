`timescale 1ns / 1ps

module Homo_FPGA_Top (

    input  wire clk,
    input  wire rst,   // active LOW

    output wire led_done,
    output wire led_ok,

    output reg [6:0] seg,
    output reg [7:0] an   // ✅ FIXED (was [3:0])

);

    parameter DEPTH = 4096;

    // MEMORY
    reg [31:0] input_mem  [0:DEPTH-1];
    reg [31:0] output_mem [0:DEPTH-1];

    initial begin
        $readmemh("image.mem", input_mem);
    end

    // CONTROL
    reg [11:0] addr;
    reg [1:0] state;
    reg error;

    localparam IDLE=0, PROC=1, DONE=2;

    // LFSR
    reg [7:0] lfsr;
    wire feedback = lfsr[7] ^ lfsr[5] ^ lfsr[4] ^ lfsr[3];

    always @(posedge clk) begin
        if (!rst)
            lfsr <= 8'hA5;
        else if (state == PROC)
            lfsr <= {lfsr[6:0], feedback};
    end

    wire [7:0] key = lfsr;
    wire [7:0] brightness = 8'd40;

    // PIXELS
    wire [7:0] p0 = input_mem[addr][7:0];
    wire [7:0] p1 = input_mem[addr][15:8];
    wire [7:0] p2 = input_mem[addr][23:16];
    wire [7:0] p3 = input_mem[addr][31:24];

    // EXPECTED
    wire [7:0] e0 = (p0 + brightness) & 8'hFF;
    wire [7:0] e1 = (p1 + brightness) & 8'hFF;
    wire [7:0] e2 = (p2 + brightness) & 8'hFF;
    wire [7:0] e3 = (p3 + brightness) & 8'hFF;

    wire [31:0] expected = {e3, e2, e1, e0};

    // HOMOMORPHIC
    wire [7:0] c0 = (p0 + key) & 8'hFF;
    wire [7:0] c1 = (p1 + key) & 8'hFF;
    wire [7:0] c2 = (p2 + key) & 8'hFF;
    wire [7:0] c3 = (p3 + key) & 8'hFF;

    wire [7:0] c0_b = (c0 + brightness) & 8'hFF;
    wire [7:0] c1_b = (c1 + brightness) & 8'hFF;
    wire [7:0] c2_b = (c2 + brightness) & 8'hFF;
    wire [7:0] c3_b = (c3 + brightness) & 8'hFF;

    wire [7:0] d0 = (c0_b - key) & 8'hFF;
    wire [7:0] d1 = (c1_b - key) & 8'hFF;
    wire [7:0] d2 = (c2_b - key) & 8'hFF;
    wire [7:0] d3 = (c3_b - key) & 8'hFF;

    wire [31:0] result = {d3, d2, d1, d0};

    // CYCLE COUNT
    reg [15:0] cycle_count;
    reg [15:0] final_count;

    always @(posedge clk) begin
        if (!rst) begin
            cycle_count <= 0;
            final_count <= 0;
        end else begin
            if (state == IDLE)
                cycle_count <= 0;
            else if (state == PROC)
                cycle_count <= cycle_count + 1;

            if (state == DONE)
                final_count <= cycle_count;
        end
    end

    // FSM
    always @(posedge clk) begin
        if (!rst) begin
            addr  <= 0;
            state <= IDLE;
            error <= 0;
        end else begin
            case(state)

                IDLE: state <= PROC;

                PROC: begin
                    output_mem[addr] <= result;

                    if (result != expected)
                        error <= 1;

                    if (addr == DEPTH-1)
                        state <= DONE;
                    else
                        addr <= addr + 1;
                end

                DONE: state <= DONE;

            endcase
        end
    end

    // 7-SEG DECODER
    function [6:0] seg7;
        input [3:0] x;
        begin
            case(x)
                0: seg7=7'b1000000;
                1: seg7=7'b1111001;
                2: seg7=7'b0100100;
                3: seg7=7'b0110000;
                4: seg7=7'b0011001;
                5: seg7=7'b0010010;
                6: seg7=7'b0000010;
                7: seg7=7'b1111000;
                8: seg7=7'b0000000;
                9: seg7=7'b0010000;
                default: seg7=7'b1111111;
            endcase
        end
    endfunction

    // DIGITS
    reg [3:0] ones, tens, hundreds, thousands;
    integer temp;

    always @(*) begin
        temp = final_count;

        thousands = temp / 1000;
        temp = temp % 1000;

        hundreds = temp / 100;
        temp = temp % 100;

        tens = temp / 10;
        ones = temp % 10;
    end

    // MULTIPLEX (FIXED ORDER)
    reg [15:0] refresh;
    always @(posedge clk) begin
        if (!rst)
            refresh <= 0;
        else
            refresh <= refresh + 1;
    end

    wire [1:0] mux = refresh[15:14];

    always @(*) begin
        case(mux)
            2'b00: begin an=8'b11111110; seg=seg7(thousands); end
            2'b01: begin an=8'b11111101; seg=seg7(hundreds); end
            2'b10: begin an=8'b11111011; seg=seg7(tens); end
            2'b11: begin an=8'b11110111; seg=seg7(ones); end
        endcase
    end

    assign led_done = (state == DONE);
    assign led_ok   = (state == DONE) && !error;

endmodule
