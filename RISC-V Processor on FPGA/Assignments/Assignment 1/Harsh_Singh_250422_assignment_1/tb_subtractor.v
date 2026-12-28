module tb_subtractor;

    reg signed [2:0] A;
    reg signed [2:0] B;

    wire signed [3:0] D;

    integer i, j;

    subtractor uut (
        .A(A),
        .B(B),
        .D(D)
    );

    initial begin

        // Generate waveform file
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        $display("A\tB\tD");
        $display("----------------");

        A = 3;
        B = -2;
        #10;

        $display("%0d\t%0d\t%0d", A, B, D);

        A = 2;
        B = 2;
        #10;

        $display("%0d\t%0d\t%0d", A, B, D);

        A = -3;
        B = 2;
        #10;

        $display("%0d\t%0d\t%0d", A, B, D);

        for (i = -4; i <= 3; i = i + 1) begin
            for (j = -4; j <= 3; j = j + 1) begin

                A = i;
                B = j;

                #10;

                $display("%0d\t%0d\t%0d", A, B, D);

            end
        end

        $finish;

    end

endmodule