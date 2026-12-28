
module tb_subtractor;

    reg signed [2:0] A;
    reg signed [2:0] B;
    wire signed [3:0] Result;

    subtractor uut (
        .A(A),
        .B(B),
        .Result(Result)
    );

    initial begin

        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        A = 3;  B = 1;
        #10;
        $display("A=%0d B=%0d Result=%0d", A, B, Result);

        A = 2;  B = 2;
        #10;
        $display("A=%0d B=%0d Result=%0d", A, B, Result);

        A = -3; B = 2;
        #10;
        $display("A=%0d B=%0d Result=%0d", A, B, Result);

        $finish;
    end

endmodule
