`timescale 1ns/1ps

module tb_subtractor_3bit;
    reg  signed [2:0] A, B;
    wire signed [2:0] diff;
    wire              overflow;

    subtractor_3bit uut (
        .A(A),
        .B(B),
        .diff(diff),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("subtractor_3bit.vcd");
        $dumpvars(0, tb_subtractor_3bit);

        $display("Time\t A\t B\t | diff\t overflow\t Case");
        $monitor("%0t\t %0d\t %0d\t | %0d\t %b", $time, A, B, diff, overflow);

        // Case 1: A > B
        A =  3'sd3;  B =  3'sd1;  #10; //  3 -  1 =  2
        A = -3'sd2;  B = -3'sd4;  #10; // -2 - -4 =  2

        // Case 2: A == B
        A =  3'sd2;  B =  3'sd2;  #10; //  2 -  2 =  0
        A = -3'sd3;  B = -3'sd3;  #10; // -3 - -3 =  0

        // Case 3: A < B
        A =  3'sd1;  B =  3'sd3;  #10; //  1 -  3 = -2
        A = -3'sd3;  B =  3'sd0;  #10; // -3 -  0 = -3

        // Overflow case (3 - (-2) = +5, exceeds 3-bit signed range)
        A =  3'sd3;  B = -3'sd2;  #10;

        $finish;
    end
endmodule