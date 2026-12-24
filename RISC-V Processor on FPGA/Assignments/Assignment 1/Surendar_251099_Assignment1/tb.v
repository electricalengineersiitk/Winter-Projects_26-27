`timescale 1ns/1ns
module tb;
    reg signed [2:0] a, b;
    wire signed [3:0] diff;

    subtractor uut(.a(a), .b(b), .diff(diff));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        $monitor("a=%d b=%d diff=%d", a, b, diff);

        a =  3; b =  1; #10;   // A > B, expect  2
        a = -2; b = -2; #10;   // A = B, expect  0
        a = -4; b =  3; #10;   // A < B, expect -7
        $finish;
    end
endmodule