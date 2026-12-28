
`timescale 1ns/1ps

module alu_tb;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu uut(a, b, alu_ctrl, result, zero);

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        a = 10; b = 20; alu_ctrl = 0;
        #10;

        a = 30; b = 10; alu_ctrl = 1;
        #10;

        a = 25; b = 25; alu_ctrl = 1;
        #10;

        a = 32'hF0F0F0F0; b = 32'h0FF00FF0; alu_ctrl = 2;
        #10;

        a = 32'hF0F0F0F0; b = 32'h0FF00FF0; alu_ctrl = 3;
        #10;

        a = 32'hAAAAAAAA; b = 32'h55555555; alu_ctrl = 4;
        #10;

        a = 5; b = 2; alu_ctrl = 5;
        #10;

        a = 32; b = 2; alu_ctrl = 6;
        #10;

        a = -16; b = 2; alu_ctrl = 7;
        #10;

        a = -1; b = 1; alu_ctrl = 8;
        #10;

        a = 32'hFFFFFFFF; b = 1; alu_ctrl = 9;
        #10;

        a = 10; b = 20; alu_ctrl = 10;
        #10;

        $finish;
    end

endmodule
