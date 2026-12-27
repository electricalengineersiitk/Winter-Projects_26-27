`timescale 1ns/1ps

module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu uut (.a(a),.b(b),.alu_ctrl(alu_ctrl),.result(result),.zero(zero));

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        alu_ctrl = 4'b0000; a = 32'd10; b = 32'd20; #10;
        alu_ctrl = 4'b0001; a = 32'd20; b = 32'd5; #10;
        alu_ctrl = 4'b0001; a = 32'h12345678; b = 32'h12345678; #10;



        alu_ctrl = 4'b0010; a = 32'hF0F0F0F0; b = 32'hFF00FF00; #10;
        alu_ctrl = 4'b0011; a = 32'hF0F0F0F0; b = 32'h0F0F0000; #10;
        alu_ctrl = 4'b0100; a = 32'hAAAAAAAA; b = 32'hFFFF0000; #10;



        alu_ctrl = 4'b0101; a = 32'h00000001; b = 32'd4; #10;
        alu_ctrl = 4'b0101; a = 32'h00000001; b = 32'h00000023; #10;
        alu_ctrl = 4'b0110; a = 32'h80000000; b = 32'd4; #10;
        alu_ctrl = 4'b0111; a = 32'h80000000; b = 32'd4; #10;
        alu_ctrl = 4'b0111; a = 32'h40000000; b = 32'd4; #10;



        alu_ctrl = 4'b1000; a = 32'hFFFFFFFF; b = 32'h00000001; #10;
        alu_ctrl = 4'b1000; a = 32'h00000001; b = 32'hFFFFFFFF; #10;
        alu_ctrl = 4'b1001; a = 32'hFFFFFFFF; b = 32'h00000001; #10;
        alu_ctrl = 4'b1001; a = 32'h00000001; b = 32'hFFFFFFFF; #10;



        alu_ctrl = 4'b1010; a = 32'h12345678; b = 32'h9ABCDEF0; #10;
        alu_ctrl = 4'b1111; a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; #10;

        $finish;
    end
endmodule