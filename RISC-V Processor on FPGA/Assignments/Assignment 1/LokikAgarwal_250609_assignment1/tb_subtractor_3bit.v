`timescale 1ns/1ps

module tb_subtractor_3bit;
    reg  signed [2:0] a;
    reg  signed [2:0] b;
    wire signed [2:0] diff;
    wire              cout;
    wire              overflow;

    subtractor_3bit uut (
        .a(a),
        .b(b),
        .diff(diff),
        .cout(cout),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("subtractor_3bit.vcd");
        $dumpvars(0, tb_subtractor_3bit);

        $display("Time |   A (bin)  |   B (bin)  | Diff (bin) | cout | ovf | Case");
        $display("-----+------------+------------+------------+------+-----+-----");
        $monitor("%4t | %2d (%03b)  | %2d (%03b)  | %3d (%03b)  |  %b   |  %b  |",
                 $time, a, a, b, b, diff, diff, cout, overflow);

        // Case 1: A > B
        a =  3'sd3; b =  3'sd1; #10; //  3 -  1 =  2
        a =  3'sd2; b = -3'sd1; #10; //  2 - (-1) =  3
        a = -3'sd1; b = -3'sd3; #10; // -1 - (-3) =  2

        // Case 2: A = B
        a =  3'sd0; b =  3'sd0; #10; //  0 -  0 =  0
        a =  3'sd3; b =  3'sd3; #10; //  3 -  3 =  0
        a = -3'sd2; b = -3'sd2; #10; // -2 - (-2) = 0

        // Case 3: A < B
        a =  3'sd1; b =  3'sd3; #10; //  1 -  3 = -2
        a = -3'sd3; b =  3'sd1; #10; // -3 -  1 = -4
        a = -3'sd4; b = -3'sd1; #10; // -4 - (-1) = -3

        $finish;
    end
endmodule
