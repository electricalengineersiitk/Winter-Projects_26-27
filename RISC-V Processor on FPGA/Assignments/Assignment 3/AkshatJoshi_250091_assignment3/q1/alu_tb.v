`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a;
    reg  [31:0] b;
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
        $monitor("t=%0t ctrl=%b a=%h b=%h -> res=%h zero=%b",
                 $time, alu_ctrl, a, b, result, zero);

        a = 32'd15;        b = 32'd27;        alu_ctrl = 4'b0000; #10;
        a = 32'd50;        b = 32'd20;        alu_ctrl = 4'b0001; #10;
        a = 32'h12345678; b = 32'h12345678; alu_ctrl = 4'b0001; #10;
        a = 32'hFF00FF00; b = 32'h0F0F0F0F; alu_ctrl = 4'b0010; #10;
        a = 32'hF0000000; b = 32'h0000000F; alu_ctrl = 4'b0011; #10;
        a = 32'hAAAA5555; b = 32'hFFFF0000; alu_ctrl = 4'b0100; #10;
        a = 32'h00000004; b = 32'd33;        alu_ctrl = 4'b0101; #10;
        a = 32'h80000000; b = 32'd4;         alu_ctrl = 4'b0110; #10;
        a = 32'hF0000000; b = 32'd4;         alu_ctrl = 4'b0111; #10;
        a = 32'hFFFFFFFF; b = 32'h00000001; alu_ctrl = 4'b1000; #10;
        a = 32'hFFFFFFFF; b = 32'h00000001; alu_ctrl = 4'b1001; #10;
        a = 32'hDEADBEEF; b = 32'hCAFEBABE; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule