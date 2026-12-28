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

        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000; #10;

        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001; #10;

        a = 32'd15; b = 32'd15; alu_ctrl = 4'b0001; #10;

        a = 32'hF0F0_00FF; b = 32'h0FF0_0F0F; alu_ctrl = 4'b0010; #10;

        a = 32'hF0F0_00FF; b = 32'h0FF0_0F0F; alu_ctrl = 4'b0011; #10;

        a = 32'hAAAA_AAAA; b = 32'h5555_5555; alu_ctrl = 4'b0100; #10;

        a = 32'h0000_0005; b = 32'd33; alu_ctrl = 4'b0101; #10;

        a = 32'h8000_0010; b = 32'd4; alu_ctrl = 4'b0110; #10;

        a = 32'hF000_0010; b = 32'd4; alu_ctrl = 4'b0111; #10;

        a = 32'hFFFF_FFFF; b = 32'd1; alu_ctrl = 4'b1000; #10;

        a = 32'hFFFF_FFFF; b = 32'd1; alu_ctrl = 4'b1001; #10;

        a = 32'd25; b = 32'd10; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule
