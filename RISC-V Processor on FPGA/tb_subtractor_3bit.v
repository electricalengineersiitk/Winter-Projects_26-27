`timescale 1ns / 1ps

module tb_subtractor_3bit;
    reg  signed [2:0] A;
    reg  signed [2:0] B;
    wire signed [2:0] Diff;
    wire              Overflow;

    subtractor_3bit uut (
        .A(A),
        .B(B),
        .Diff(Diff),
        .Overflow(Overflow)
    );

    initial begin
        $dumpfile("subtractor_3bit.vcd");
        $dumpvars(0, tb_subtractor_3bit);

        // Case 1: A > B
        A = 3'sd3;  B = 3'sd1;  #10; 
        A = 3'sd1;  B = -3'sd2; #10; 
        A = -3'sd1; B = -3'sd3; #10; 

        // Case 2: A == B
        A = 3'sd2;  B = 3'sd2;  #10;
        A = 3'sd0;  B = 3'sd0;  #10; 
        A = -3'sd3; B = -3'sd3; #10; 

        // Case 3: A < B
        A = 3'sd1;  B = 3'sd3;  #10; 
        A = -3'sd3; B = 3'sd1;  #10; 
        A = -3'sd4; B = -3'sd1; #10; 

        // Overflow demonstration 
        A = -3'sd4; B = 3'sd1;  #10;

        $finish;
    end
endmodule
