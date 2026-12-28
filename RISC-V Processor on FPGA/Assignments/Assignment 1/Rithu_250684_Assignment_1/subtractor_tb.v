`timescale 1ns/1ps

module subtractor_tb;
    reg  signed [2:0] A, B;
    wire signed [2:0] Diff;
    wire              Overflow;

    subtractor_3bit uut (.A(A), .B(B), .Diff(Diff), .Overflow(Overflow));

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_tb);
        $monitor("t=%0t  A=%d  B=%d  Diff=%d  Ovf=%b", $time, A, B, Diff, Overflow);

        // Case 1: A > B
        A = 3'sd3;  B = 3'sd1;  #10;   // 3 - 1 = 2
        A = 3'sd2;  B = -3'sd1; #10;   // 2 - (-1) = 3
        // Case 2: A = B
        A = 3'sd2;  B = 3'sd2;  #10;   // 0
        A = -3'sd2; B = -3'sd2; #10;   // 0
        // Case 3: A < B
        A = 3'sd1;  B = 3'sd3;  #10;   // -2
        A = -3'sd3; B = 3'sd1;  #10;   // -4
        // Overflow 
        A = 3'sd3;  B = -3'sd4; #10;   // 3 - (-4) = 7 
        A = -3'sd4; B = 3'sd1;  #10;   // -4 - 1 = -5 

        $finish;
    end
endmodule