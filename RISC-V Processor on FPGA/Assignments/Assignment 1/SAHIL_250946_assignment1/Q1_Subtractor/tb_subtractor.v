`timescale 1ns/1ps

module tb_subtractor;

    reg signed [2:0] A, B;
    wire signed [3:0] Diff;

    subtractor uut (
        .A(A),
        .B(B),
        .Diff(Diff)
    );

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        $monitor("Time=%0t A=%0d B=%0d Diff=%0d",
                 $time, A, B, Diff);

        A=3;  B=-2; #10;
        A=1;  B=1;  #10;
        A=-3; B=2;  #10;

        $finish;
    end

endmodule
