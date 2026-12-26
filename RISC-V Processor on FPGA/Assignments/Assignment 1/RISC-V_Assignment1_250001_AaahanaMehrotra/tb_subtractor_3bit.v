`timescale 1ns/1ps

module tb_subtractor_3bit;
    reg  signed [2:0] a;
    reg  signed [2:0] b;
    wire signed [2:0] diff;
    wire              overflow;

    subtractor_3bit dut (
        .a(a),
        .b(b),
        .diff(diff),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("subtractor_3bit.vcd");
        $dumpvars(0, tb_subtractor_3bit);

        a = 3'sd3;  b = 3'sd1;  #10;
        a = 3'sd2;  b = -3'sd2; #10;
        a = 3'sd2;  b = 3'sd2;  #10;
        a = -3'sd3; b = -3'sd3; #10;
        a = 3'sd1;  b = 3'sd3;  #10;
        a = -3'sd4; b = 3'sd3;  #10;
        a = 3'sd3;  b = -3'sd4; #10;

        $finish;
    end
endmodule