`timescale 1ns/1ps

// Testbench for the 3-bit signed subtractor.
// Covers A > B, A = B and A < B (positive, negative and mixed signs),
// plus the two overflow cases. Each result is checked against the
// expected value computed by the simulator.

module tb_subtractor_3b;
    reg  signed [2:0] A, B;
    wire signed [2:0] diff;
    wire              cout, overflow;

    integer expected;   // true (unbounded) result of A - B
    integer errors = 0;

    subtractor_3b dut (
        .A(A), .B(B), .diff(diff), .cout(cout), .overflow(overflow)
    );

    task check(input signed [2:0] a, input signed [2:0] b, input [8*5-1:0] relation);
        begin
            A = a; B = b;
            #10;
            expected = a - b;
            if (overflow !== (expected > 3 || expected < -4) ||
                (!overflow && diff !== expected[2:0])) begin
                $display("FAIL  %s  A=%2d B=%2d  diff=%2d ovf=%b  (expected %2d)",
                         relation, A, B, diff, overflow, expected);
                errors = errors + 1;
            end else
                $display("PASS  %s  A=%2d (%b)  B=%2d (%b)  diff=%2d (%b)  ovf=%b",
                         relation, A, A, B, B, diff, diff, overflow);
        end
    endtask

    initial begin
        $dumpfile("subtractor_3b.vcd");
        $dumpvars(0, tb_subtractor_3b);

        $display("---- A > B ----");
        check( 3'sd3,  3'sd1, "A>B  ");   //  3 -  1 =  2
        check( 3'sd2, -3'sd1, "A>B  ");   //  2 - -1 =  3
        check(-3'sd1, -3'sd3, "A>B  ");   // -1 - -3 =  2
        check( 3'sd0, -3'sd2, "A>B  ");   //  0 - -2 =  2

        $display("---- A = B ----");
        check( 3'sd0,  3'sd0, "A=B  ");   //  0
        check( 3'sd2,  3'sd2, "A=B  ");   //  0
        check(-3'sd3, -3'sd3, "A=B  ");   //  0
        check(3'sb100, 3'sb100, "A=B  ");   //  0

        $display("---- A < B ----");
        check( 3'sd1,  3'sd3, "A<B  ");   //  1 -  3 = -2
        check(-3'sd2,  3'sd1, "A<B  ");   // -2 -  1 = -3
        check(3'sb100, -3'sd1, "A<B  ");   // -4 - -1 = -3
        check( 3'sd0,  3'sd3, "A<B  ");   //  0 -  3 = -3

        $display("---- overflow ----");
        check( 3'sd3, 3'sb100, "A>B  ");   //  3 - -4 =  7  -> overflow
        check(3'sb100,  3'sd1, "A<B  ");   // -4 -  1 = -5  -> overflow

        #10;
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule
