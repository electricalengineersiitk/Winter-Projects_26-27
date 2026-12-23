`timescale  1ns/1ps

module subtractor_3bit_tb;
    // Testnemch signals
    reg signed [2:0]A;
    reg signed [2:0]B;
    wire signed [2:0]Diff;
    wire Overflow;

    // Instantiate Test
    subtractor_3bit Test (.A(A), .B(B), .Diff(Diff), .Overflow(Overflow));

    initial 
    begin
        $dumpfile("3bit_subtractor.vcd");
        $dumpvars(0, subtractor_3bit_tb);

        $monitor("Time=%0t | A=%0d (%b) | B=%0d (%b) | Diff=%0d (%b) | Overflow=%b",$time, A, A, B, B, Diff, Diff, Overflow);
        // A(3) > B(1): A-B = 2
        A = 3'sd3; B = 3'sd1; #10;

        //A(-4) == B(-4): A-B = 0
        A = 3'sb100; B = 3'sb100; #10;

        // A(-2) < B(2): A-B = -4
        A = -3'sd2; B = 3'sd2; #10;

        // overflow: A(-3) B(3): A-B = -6
        A = -3'sd3; B = 3'sd3; #10; 
        $finish;
    end

endmodule