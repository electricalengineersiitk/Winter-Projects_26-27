`timescale 1ns/1ps

module subtractor_tb;
    reg  signed [2:0] A, B;
    wire signed [2:0] diff;
    wire              cout, overflow;

    // Instantiate the Unit Under Test (UUT)
    subtractor_3bit uut (
        .A(A),
        .B(B),
        .diff(diff),
        .cout(cout),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_tb);

        $monitor("Time=%0t | A=%d (%b) | B=%d (%b) | diff=%d (%b) | overflow=%b",
                 $time, A, A, B, B, diff, diff, overflow);

        // --- Case 1: A > B ---
        A = 3'sd3;  B= 3'sd1;   //3- 1=2
        #10;
        A = 3'sd2;  B = -3'sd1;  // 2-(-1) = 3
        #10;
        A = -3'sd1; B =-3'sd3;  //-1 -(-3)=2
        #10;

        // --- Case 2: A == B ---
        A = 3'sd2;  B = 3'sd2;   // 2 -2 =  0
        #10;
        A = -3'sd3; B = -3'sd3;  //-3- (-3)=0
        #10;
        A = 3'sd0;  B = 3'sd0;   // 0 -0 =0
        #10;

        // --- Case 3: A < B ---
        A = 3'sd1;  B = 3'sd3;   //1 -3 = -2
        #10;
        A = -3'sd2; B = 3'sd1;   //-2 - 1 = -3
        #10;
        A = -3'sd4; B = -3'sd1;  // -4 -(-1) = -3
        #10;

        // Overflow Example
        A = 3'sd3;  B = -3'sd2;  // 3 -(-2)= 5 (overflows 3-bit signed range)
        #10;

        $finish;
    end
endmodule