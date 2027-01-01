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

        a = 32'd15; b = 32'd10; alu_ctrl = 4'b0000; #10; // ADD
        a = 32'd25; b = 32'd25; alu_ctrl = 4'b0001; #10; // SUB equal -> zero=1
        a = 32'hFF00_F0F0; b = 32'h0F00_FFFF; alu_ctrl = 4'b0010; #10; // AND
        a = 32'h1234_0000; b = 32'h0000_5678; alu_ctrl = 4'b0011; #10; // OR
        a = 32'hAAAA_5555; b = 32'hFFFF_0000; alu_ctrl = 4'b0100; #10; // XOR
        a = 32'h0000_0003; b = 32'hFFFF_FFE2; alu_ctrl = 4'b0101; #10; // SLL (b[4:0]=2)
        a = 32'h8000_0000; b = 32'hFFFF_FFE4; alu_ctrl = 4'b0110; #10; // SRL (b[4:0]=4)
        a = -32'sd64;      b = 32'hFFFF_FFE3; alu_ctrl = 4'b0111; #10; // SRA (b[4:0]=3)
        a = -32'sd1;       b = 32'sd1;        alu_ctrl = 4'b1000; #10; // SLT -> 1
        a = -32'sd1;       b = 32'sd1;        alu_ctrl = 4'b1001; #10; // SLTU -> 0
        a = 32'd123;       b = 32'd456;       alu_ctrl = 4'b1111; #10; // unsupported -> 0

        $finish;
    end
endmodule