
`timescale 1ns/1ps

module tb_subtractor;

    reg signed [2:0] A, B;

    wire signed [3:0] diff;
    wire gt, eq, lt;

    subtractor uut (
        .A(A),
        .B(B),
        .diff(diff),
        .gt(gt),
        .eq(eq),
        .lt(lt)
    );

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        $monitor("Time=%0t | A=%0d | B=%0d | Diff=%0d | gt=%b eq=%b lt=%b",
                 $time, A, B, diff, gt, eq, lt);

        A = 3;  B = 1;
        #10;

        A = 2;  B = 2;
        #10;

        A = -2; B = 1;
        #10;

        A = 3;  B = -4;
        #10;

        A = -4; B = 3;
        #10;

        $finish;
    end

endmodule


