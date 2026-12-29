`timescale 1ns / 1ns


module tb_subtractor;

    reg signed [2:0] A;
    reg signed [2:0] B;

    wire signed [3:0] D;

    subtractor uut (.A(A),.B(B),.D(D));

    initial begin

        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        A = 3;
        B = 1;
        #10;
        $display("A = %d, B = %d, D = %d", A, B, D);

        A = 2;
        B = 2;
        #10;
        $display("A = %d, B = %d, D = %d", A, B, D);

        A = 1;
        B = 3;
        #10;
        $display("A = %d, B = %d, D = %d", A, B, D);

        $finish;

    end

endmodule