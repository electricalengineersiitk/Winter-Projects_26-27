
`timescale 1ns/1ps

module subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [3:0] D
);

    // Sign extend both 3-bit inputs to 4 bits
    wire signed [3:0] A_ext;
    wire signed [3:0] B_ext;

    assign A_ext = {A[2], A};
    assign B_ext = {B[2], B};

    // Two's complement of B = Invert B + 1
    wire [3:0] B_complement;

    assign B_complement = (~B_ext) + 4'b0001;

    // A - B = A + (~B + 1)
    assign D = A_ext + B_complement;

endmodule




module tb_subtractor;

    reg signed [2:0] A;
    reg signed [2:0] B;

    wire signed [3:0] D;

    integer errors;

    // Instantiate the subtractor
    subtractor_3bit uut (
        .A(A),
        .B(B),
        .D(D)
    );

    // Task to apply inputs and verify output
    task test_case;
        input signed [2:0] test_A;
        input signed [2:0] test_B;
        input signed [3:0] expected_D;

        begin
            A = test_A;
            B = test_B;

            #10;

            $display("%0d       %0d       %0d",
                     A, B, D);

            if (D !== expected_D) begin
                $display("TEST FAILED!");
                $display("Expected: %0d, Got: %0d",
                         expected_D, D);
                errors = errors + 1;
            end
            else begin
                $display("TEST PASSED!");
            end
        end
    endtask


    // Main simulation
    initial begin

        // Initialize error counter
        errors = 0;

        // Generate waveform file
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_subtractor);

        $display("--------------------------------");
        $display("3-BIT SIGNED SUBTRACTOR");
        $display("--------------------------------");
        $display("A       B       D");
        $display("--------------------------------");

        // Test 1: A > B
        test_case(3, 2, 1);

        // Test 2: A = B
        test_case(-2, -2, 0);

        // Test 3: A < B
        test_case(-3, 2, -5);

        // Test 4: Minimum A and maximum B
        test_case(-4, 3, -7);

        // Test 5: Maximum A and minimum B
        test_case(3, -4, 7);

        // Final test report
        $display("--------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("FAILED TESTS: %0d", errors);

        $display("--------------------------------");

        $finish;

    end

endmodule


//
// 1. Compile:
//    iverilog -g2012 -o subtractor.vvp assignment1.v
//
// 2. Run:
//    vvp subtractor.vvp
//
// 3. Open GTKWave:
//    gtkwave subtractor.vcd
//
// Generated files:
//    assignment1.v
//    subtractor.vvp
//    subtractor.vcd
// ============================================================
