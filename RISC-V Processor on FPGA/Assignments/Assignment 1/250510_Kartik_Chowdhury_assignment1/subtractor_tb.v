`timescale 1ns/1ps

module subtractor_tb;

    reg signed [2:0] A;
    reg signed [2:0] B;

    wire signed [3:0] D;

    // Instantiate the subtractor module
    subtractor uut (
        .A(A),
        .B(B),
        .D(D)
    );

    initial begin

        // Generate waveform file
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_tb);

        // Display simulation results
        $display("Time\tA\tB\tD");
        $monitor("%0t\t%0d\t%0d\t%0d",
                  $time, A, B, D);

        // Test Case 1: A > B
        A = 3;
        B = -2;
        #10;

        // Test Case 2: A = B
        A = 2;
        B = 2;
        #10;

        // Test Case 3: A < B
        A = -3;
        B = 2;
        #10;

        $finish;

    end

endmodule