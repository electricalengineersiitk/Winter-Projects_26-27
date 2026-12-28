`timescale 1ns/1ps

module alu_tb;

    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu dut (
        .a(a), .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD: 15 + 10 = 25
        a = 32'd15;  b = 32'd10; alu_ctrl = 4'b0000; #10;

        // SUB: equal operands -> result 0, zero flag should be 1
        a = 32'd7;   b = 32'd7;  alu_ctrl = 4'b0001; #10;

        // SUB: normal case, 20 - 8 = 12
        a = 32'd20;  b = 32'd8;  alu_ctrl = 4'b0001; #10;

        // AND
        a = 32'hFF00FF00; b = 32'h0F0F0F0F; alu_ctrl = 4'b0010; #10;

        // OR
        a = 32'hFF00FF00; b = 32'h00FF00FF; alu_ctrl = 4'b0011; #10;

        // XOR
        a = 32'hAAAAAAAA; b = 32'hFFFFFFFF; alu_ctrl = 4'b0100; #10;

        // SLL: shift by 4 (uses lower 5 bits of b only)
        a = 32'h0000000F; b = 32'd4; alu_ctrl = 4'b0101; #10;

        // SLL: shift amount with upper bits set, only lower 5 bits (b[4:0]) used
        a = 32'h00000001; b = 32'h00000024; alu_ctrl = 4'b0101; #10; // b[4:0]=4 -> shift by 4

        // SRL: zero-fill shift on a negative-looking pattern
        a = 32'hF0000000; b = 32'd4; alu_ctrl = 4'b0110; #10;

        // SRA: negative operand, sign-fill shift (-16 >>> 2 = -4)
        a = -32'd16; b = 32'd2; alu_ctrl = 4'b0111; #10;

        // SRA: another negative operand check (-1 >>> 5 = -1)
        a = -32'd1; b = 32'd5; alu_ctrl = 4'b0111; #10;

        // SLT (signed): -1 < +1 should be TRUE (1)
        a = -32'd1; b = 32'd1; alu_ctrl = 4'b1000; #10;

        // SLTU (unsigned): -1 (0xFFFFFFFF, largest unsigned) < +1 should be FALSE (0)
        a = -32'd1; b = 32'd1; alu_ctrl = 4'b1001; #10;

        // SLT (signed): +1 < -1 should be FALSE (0)
        a = 32'd1; b = -32'd1; alu_ctrl = 4'b1000; #10;

        // SLTU (unsigned): +1 < -1(=0xFFFFFFFF) should be TRUE (1)
        a = 32'd1; b = -32'd1; alu_ctrl = 4'b1001; #10;

        // Unsupported control code -> result forced to 0, zero flag = 1
        a = 32'd99; b = 32'd5; alu_ctrl = 4'b1111; #10;

        $finish;
    end

    initial begin
        $monitor("t=%0t alu_ctrl=%b a=%d(%h) b=%d(%h) -> result=%d(%h) zero=%b",
                  $time, alu_ctrl, a, a, b, b, result, result, zero);
    end

endmodule
