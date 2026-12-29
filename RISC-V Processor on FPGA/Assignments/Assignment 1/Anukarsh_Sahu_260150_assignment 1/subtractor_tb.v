`timescale 1ns/1ps

module subtractor_tb;
    reg signed [2:0] A;
    reg signed [2:0] B;
    wire signed [3:0] difference;

    subtractor dut (
        .A(A),
        .B(B),
        .difference(difference)
    );

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_tb);

        // A > B: 3 - (-2) = 5
        A = 3;  B = -2; #10;

        // A = B: -3 - (-3) = 0
        A = -3; B = -3; #10;

        // A < B: -4 - 3 = -7
        A = -4; B = 3; #10;

        $finish;
    end
endmodule