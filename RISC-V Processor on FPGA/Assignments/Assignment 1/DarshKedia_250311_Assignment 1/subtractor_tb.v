`timescale 1ns/1ps

module subtractor_tb;

    reg  signed [2:0] a, b;
    wire signed [3:0] diff;

    subtractor uut (.a(a), .b(b), .diff(diff));

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_tb);
        $monitor("a = %d, b = %d, diff = %d", a, b, diff);

        a = 3;  b = 1;  #10;
        a = 2;  b = -3; #10;
        a = 2;  b = 2;  #10;
        a = -3; b = -3; #10;
        a = 1;  b = 3;  #10;
        a = -4; b = 3;  #10;

        $finish;
    end

endmodule
