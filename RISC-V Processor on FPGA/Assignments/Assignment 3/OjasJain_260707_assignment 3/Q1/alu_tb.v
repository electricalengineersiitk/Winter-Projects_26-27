`timescale 1ns/1ns

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero));

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD: 15 + 10 = 25
        a = 32'd15;  b = 32'd10;  alu_ctrl = 4'b0000; #10;

        // SUB: 15 - 10 = 5, and equal operands (42 - 42 = 0, zero = 1)
        a = 32'd15;  b = 32'd10;  alu_ctrl = 4'b0001; #10;
        a = 32'd42;  b = 32'd42;  alu_ctrl = 4'b0001; #10;

        // AND (8), OR (14), XOR (6)
        a = 32'd12;  b = 32'd10;  alu_ctrl = 4'b0010; #10;
        a = 32'd12;  b = 32'd10;  alu_ctrl = 4'b0011; #10;
        a = 32'd12;  b = 32'd10;  alu_ctrl = 4'b0100; #10;

        // SLL: 1 << 4 = 16, and upper bits ignored (36 -> b[4:0] = 4 -> 16)
        a = 32'd1;   b = 32'd4;   alu_ctrl = 4'b0101; #10;
        a = 32'd1;   b = 32'd36;  alu_ctrl = 4'b0101; #10;

        // SRL: 16 >> 2 = 4
        a = 32'd16;  b = 32'd2;   alu_ctrl = 4'b0110; #10;

        // SRA (negative): -16 >>> 2 = -4, masked (-32 >>> 34 = -8), and by 31 (-1)
        a = -32'd16; b = 32'd2;   alu_ctrl = 4'b0111; #10;
        a = -32'd32; b = 32'd34;  alu_ctrl = 4'b0111; #10;
        a = -32'd16; b = 32'd31;  alu_ctrl = 4'b0111; #10;

        // SLT (1) & SLTU (0, zero = 1): -1 vs +1
        a = -32'd1;  b = 32'd1;   alu_ctrl = 4'b1000; #10;
        a = -32'd1;  b = 32'd1;   alu_ctrl = 4'b1001; #10;

        // Unsupported control codes (result = 0, zero = 1)
        a = 32'd15;  b = 32'd10;  alu_ctrl = 4'b1010; #10;
        a = 32'd5;   b = 32'd5;   alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule