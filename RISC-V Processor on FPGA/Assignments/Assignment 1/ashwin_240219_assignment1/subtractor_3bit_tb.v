`timescale 1ns/1ps
module subtractor_3bit_tb;
    reg  signed [2:0] A, B;
    wire signed [3:0] diff;

    subtractor_3bit uut (.A(A), .B(B), .diff(diff));

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_3bit_tb);
        $monitor("t=%0t A=%0d B=%0d diff=%0d", $time, A, B, diff);

        // A > B
        A = 3'sd3;  B = 3'sd1;  #10;
        A = 3'sd2;  B = -3'sd3; #10;
        A = 3'sd3;  B = -3'sd4; #10;
        // A = B
        A = 3'sd2;  B = 3'sd2;  #10;
        A = -3'sd4; B = -3'sd4; #10;
        A = 3'sd0;  B = 3'sd0;  #10;
        // A < B
        A = 3'sd1;  B = 3'sd3;  #10;
        A = -3'sd4; B = 3'sd3;  #10;
        A = -3'sd3; B = -3'sd1; #10;

        $finish;
    end
endmodule
