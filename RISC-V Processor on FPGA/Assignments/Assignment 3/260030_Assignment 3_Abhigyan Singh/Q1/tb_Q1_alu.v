`timescale 1ns/1ps

module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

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
        $monitor("t=%0t | ctrl=%b | a=%h b=%h | res=%h zero=%b", $time, alu_ctrl, a, b, result, zero);

        // arithmetic & bitwise checks
        a = 32'd18; b = 32'd7;
        alu_ctrl = 4'b0000; #10; // ADD: 25
        alu_ctrl = 4'b0001; #10; // SUB: 11

        a = 32'h0000_00F3; b = 32'h0000_003A;
        alu_ctrl = 4'b0010; #10; // AND
        alu_ctrl = 4'b0011; #10; // OR
        alu_ctrl = 4'b0100; #10; // XOR

        // equal operands for SUB -> result 0, zero flag 1
        a = 32'd99; b = 32'd99;
        alu_ctrl = 4'b0001; #10;

        // shift tests (b = 35 -> lower 5 bits b[4:0] = 3)
        a = 32'h0000_0100; b = 32'd35;
        alu_ctrl = 4'b0101; #10; // SLL by 3 -> 0x800
        alu_ctrl = 4'b0110; #10; // SRL by 3 -> 0x020

        // SRA with negative operand (-32 >>> 3 = -4)
        a = -32'sd32; b = 32'd3;
        alu_ctrl = 4'b0111; #10;

        // compare -1 and +1 (signed vs unsigned)
        a = -32'sd1; b = 32'sd1;
        alu_ctrl = 4'b1000; #10; // SLT: 1
        alu_ctrl = 4'b1001; #10; // SLTU: 0

        // unsupported ctrl code
        alu_ctrl = 4'b1100; #10;

        $finish;
    end
endmodule