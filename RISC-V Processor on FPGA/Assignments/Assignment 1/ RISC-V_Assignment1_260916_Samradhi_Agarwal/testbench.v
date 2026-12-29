
module testbench;

    reg signed [2:0] A, B;
    wire signed [3:0] D;

    subtractor uut (
        .A(A),
        .B(B),
        .D(D)
    );

    initial begin

        $dumpfile("waveform.vcd");
        $dumpvars(0, testbench);

        // Case 1: A > B
        A = 3;
        B = 1;
        #10;
        $display("A=%d B=%d D=%d", A, B, D);

        // Case 2: A = B
        A = 2;
        B = 2;
        #10;
        $display("A=%d B=%d D=%d", A, B, D);

        // Case 3: A < B
        A = 1;
        B = 3;
        #10;
        $display("A=%d B=%d D=%d", A, B, D);

        $finish;
    end

endmodule
