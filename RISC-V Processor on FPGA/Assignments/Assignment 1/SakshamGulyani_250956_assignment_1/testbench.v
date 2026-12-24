`timescale 1ns/1ps

module testbench;

    reg signed [2:0] A;
    reg signed [2:0] B;
    wire signed [3:0] Result;

    subtractor uut (
        .A(A),
        .B(B),
        .Result(Result)
    );

    initial begin

        $dumpfile("subtractor.vcd");
        $dumpvars(0, testbench);

        // Case 1: A > B
        A = 3'sd3;
        B = 3'sd1;
        #10;

        // Case 2: A = B
        A = -3'sd2;
        B = -3'sd2;
        #10;

        // Case 3: A < B
        A = -3'sd3;
        B = 3'sd2;
        #10;

        // Additional test cases
        A = 3'sd3;
        B = -3'sd4;
        #10;

        A = -3'sd4;
        B = 3'sd3;
        #10;

        $finish;

    end

    initial begin
        $monitor("Time=%0t A=%d B=%d Result=%d",
                 $time, A, B, Result);
    end

endmodule
