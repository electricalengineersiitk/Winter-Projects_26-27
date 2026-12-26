`timescale 1ns/1ps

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
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000; #10; // ADD
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001; #10; // SUB
        a = 32'd10; b = 32'd10; alu_ctrl = 4'b0001; #10; // SUB equal operands, zero flag
        a = 32'hFF00FF00; b = 32'h0F0F0F0F; alu_ctrl = 4'b0010; #10; // AND
        a = 32'hFF00FF00; b = 32'h0F0F0F0F; alu_ctrl = 4'b0011; #10; // OR
        a = 32'hFF00FF00; b = 32'h0F0F0F0F; alu_ctrl = 4'b0100; #10; // XOR
        a = 32'h00000001; b = 32'd35; alu_ctrl = 4'b0101; #10; // SLL, lower 5 bits of b
        a = 32'h80000000; b = 32'd36; alu_ctrl = 4'b0110; #10; // SRL, lower 5 bits of b
        a = -32'sd16; b = 32'd34; alu_ctrl = 4'b0111; #10; // SRA negative operand, lower 5 bits of b
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1000; #10; // SLT -1 vs +1
        a = 32'hFFFFFFFF; b = 32'd1; alu_ctrl = 4'b1001; #10; // SLTU -1 vs +1
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b1111; #10; // unsupported control code

        $finish;
    end
endmodule