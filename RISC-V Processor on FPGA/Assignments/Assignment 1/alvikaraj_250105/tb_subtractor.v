
module tb_subtractor;

    reg signed [2:0] A;
    reg signed [2:0] B;

    wire signed [3:0] diff;

    // Instantiate the subtractor
    subtractor uut (
        .A(A),
        .B(B),
        .diff(diff)
    );

    initial begin

        // Generate waveform file
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        // Display output whenever inputs change
        $monitor("Time=%0t | A=%0d | B=%0d | Difference=%0d | Binary=%b",
                 $time, A, B, diff, diff);

        // Test 1: A > B
        A = 3;
        B = -2;
        #10;

        // Test 2: A = B
        A = -2;
        B = -2;
        #10;

        // Test 3: A < B
        A = -3;
        B = 2;
        #10;

        // Additional test
        A = -4;
        B = 3;
        #10;

        $finish;

    end

endmodule
