
`timescale 1ns/1ps

module tb_subtractor;

    reg signed [2:0] A;
    reg signed [2:0] B;

    wire signed [3:0] D;

    reg signed [3:0] expected;

    integer passed;
    integer failed;

    // Instantiate the design
    subtractor uut (
        .A(A),
        .B(B),
        .D(D)
    );

    // Task to apply inputs and verify output
    task test;
        input signed [2:0] a_in;
        input signed [2:0] b_in;

        begin
            A = a_in;
            B = b_in;

            #10;

            expected = $signed({A[2], A})
                     - $signed({B[2], B});

            $display(
                "A=%0d B=%0d D=%0d Expected=%0d",
                A, B, D, expected
            );

            if (D !== expected) begin
                $display("FAIL");
                failed = failed + 1;
            end
            else begin
                $display("PASS");
                passed = passed + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        passed = 0;
        failed = 0;

        $display("Starting Subtractor Simulation");

        // Case 1: A > B
        test(3'sd3, 3'sd1);

        // Case 2: A = B
        test(3'sd2, 3'sd2);

        // Case 3: A < B
        test(-3'sd3, 3'sd2);

        // Boundary case: Maximum positive result
        test(3'sd3, 3'b100);

        // Boundary case: Minimum negative result
        test(3'b100, 3'sd3);

        // Zero subtraction
        test(3'sd0, 3'sd0);

        $display("-----------------------------");
        $display("Tests Passed = %0d", passed);
        $display("Tests Failed = %0d", failed);
        $display("-----------------------------");

        $finish;

    end

endmodule
