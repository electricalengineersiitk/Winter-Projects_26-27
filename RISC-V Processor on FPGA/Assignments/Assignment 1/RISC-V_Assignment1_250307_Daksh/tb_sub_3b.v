module tb_sub_3b;
    reg  signed [2:0] a, b;
    wire signed [2:0] diff;

    sub_3b uut (.a(a), .b(b), .diff(diff));

    initial begin
        $dumpfile("sub_3b.vcd");
        $dumpvars(0, tb_sub_3b);
        $monitor("t=%0t  a=%b (%0d)  b=%b (%0d)  |  diff=%b (%0d)",
                 $time, a, a, b, b, diff, diff);

        // A > B
        a = 3'sd3;  b = 3'sd1;   #10;   //  3 - 1  =  2
        a = -3'sd1; b = -3'sd3;  #10;   // -1 - -3 =  2
        // A = B
        a = 3'sd2;  b = 3'sd2;   #10;   //  2 - 2  =  0
        a = -3'sd3; b = -3'sd3;  #10;   // -3 - -3 =  0
        // A < B
        a = 3'sd1;  b = 3'sd3;   #10;   //  1 - 3  = -2
        a = -3'sd4; b = -3'sd1;  #10;   // -4 - -1 = -3
        $finish;
    end
endmodule
