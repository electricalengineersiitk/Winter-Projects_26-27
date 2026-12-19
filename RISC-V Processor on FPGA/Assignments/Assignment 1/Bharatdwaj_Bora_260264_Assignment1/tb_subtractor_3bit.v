`timescale 1ns / 1ps

module tb_subtractor_3bit;

    reg signed [2:0] x;
    reg signed [2:0] y;
    wire signed [2:0] diff;
    wire overflow;

    subtractor_3bit uut (
        .x(x),
        .y(y),
        .diff(diff),
        .overflow(overflow)
    );

    initial begin

        $dumpfile("subtractor_3bit.vcd");
        $dumpvars(0, tb_subtractor_3bit);
        $monitor("Time: %0t | x: %0d | y: %0d | diff: %0d | overflow: %b",
                 $time, x, y, diff, overflow);

        // Case 1: A > B
        x = 3;  y = 1;  #10;
        x = 1;  y = -2; #10;
        x = -1; y = -3; #10;

        // Case 2: A = B
        x = 2;  y = 2;  #10;
        x = -2; y = -2; #10;

        // Case 3: A < B
        x = 1;  y = 3;  #10;
        x = -3; y = 1;  #10;
        x = -3; y = -1; #10;

        // Bonus Case: Signed Overflow
        x = 2; y = -2; #10;

        $finish;

    end

endmodule
