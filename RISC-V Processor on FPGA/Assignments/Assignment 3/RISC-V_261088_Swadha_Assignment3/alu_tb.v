`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu test (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        a = 32'd15; b = 32'd25; alu_ctrl = 4'b0000; #10;
        a = 32'd50; b = 32'd20; alu_ctrl = 4'b0001; #10;
        // SUB 
        a = 32'd42; b = 32'd42; alu_ctrl = 4'b0001; #10;
        a = 32'hFF00_AA55; b = 32'h0F0F_FFFF; alu_ctrl = 4'b0010; #10;
        // OR
        a = 32'hFF00_0000; b = 32'h00FF_0000; alu_ctrl = 4'b0011; #10;
        // XOR
        a = 32'hAAAA_5555; b = 32'hFFFF_0000; alu_ctrl = 4'b0100; #10;
        // SLL lower 5 bits of b
        a = 32'h0000_0001; b = 32'd36; alu_ctrl = 4'b0101; #10;
        // SRL 5 bits of b
        a = 32'h8000_0000; b = 32'd66; alu_ctrl = 4'b0110; #10;
        // SRA 
        a = -32'sd16; b = 32'd2; alu_ctrl = 4'b0111; #10;
        // SLT 
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1000; #10;
        // SLTU 
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1001; #10;
        // result = 0
        a = 32'h1234_5678; b = 32'h9ABC_DEF0; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule
