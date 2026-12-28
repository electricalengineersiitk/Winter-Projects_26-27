module tb_subtractor_3b;
    reg  signed [2:0] a, b;
    wire signed [2:0] diff;
    wire overflow;

    subtractor_3b uut (a, b, diff, overflow);

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor_3b);
        $monitor("t=%0t a=%0d b=%0d | diff=%0d overflow=%b", $time, a, b, diff, overflow);

        // A > B
        a = 3; b = 1;  #10;   // 3-1=2
        a = 2; b = -2; #10;   // 2-(-2)=4 -> overflow (max is 3)

        // A = B
        a = 0; b = 0;  #10;   // 0
        a = -3; b = -3; #10;  // 0

        // A < B
        a = -4; b = 3; #10;   // -4-3=-7 -> overflow (min is -4)
        a = 1; b = 3;  #10;   // 1-3=-2
        a = -1; b = 0; #10;   // -1

        $finish;
    end
endmodule
