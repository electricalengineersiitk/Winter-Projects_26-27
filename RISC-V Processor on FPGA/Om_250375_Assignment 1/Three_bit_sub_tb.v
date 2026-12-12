`timescale 1ns/1ps
`include "Three_bit_sub.v"
module subtractor3_tb;
    reg  signed [2:0] A, B;
    wire signed [2:0] diff;
    wire              overflow;

    subtractor3 uut (.A(A), .B(B), .diff(diff), .overflow(overflow));

    initial begin
        $dumpfile("subtractor3.vcd");
        $dumpvars(0, subtractor3_tb);
        $monitor("t=%0t A=%b (%0d) B=%b (%0d) diff=%b (%0d) ovf=%b",
                 $time, A, A, B, B, diff, diff, overflow);

        // A > B
        A = 3'sd3;  B = 3'sd1;  #10;   // 3-1   =  2
        A = 3'sd1;  B = -3'sd2; #10;   // 1-(-2)=  3

        // A = B
        A = -3'sd3; B = -3'sd3; #10;   // -3-(-3)= 0
        A = 3'sd2;  B = 3'sd2;  #10;   //  2-2   = 0

        // A < B
        A = 3'sd1;  B = 3'sd3;  #10;   // 1-3    = -2
        A = -3'sd2; B = 3'sd1;  #10;   // -2-1   = -3

        // Overflow cases (bonus)
        A = 3'sd3;  B = -3'sd4; #10;   //  3-(-4)=  7 -> overflow
        A = -3'sd4; B = 3'sd3;  #10;   // -4-3   = -7 -> overflow

        $finish;
    end
endmodule