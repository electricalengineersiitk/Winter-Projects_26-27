`timescale 1ns/1ps

module tb_signed_subtractor_3bit;

    reg  signed [2:0] A, B;
    wire signed [3:0] diff;
    wire              gt, eq, lt;

    integer expected;
    integer pass_count, fail_count;
    integer i, j;

    // Device under test
    signed_subtractor_3bit dut (
        .A(A), .B(B), .diff(diff), .gt(gt), .eq(eq), .lt(lt)
    );

    // Apply one test and check the outputs
    task apply_and_check;
        input signed [2:0] a_in;
        input signed [2:0] b_in;
        input [63:0]       label;   // up to 8 ASCII characters
        begin
            A = a_in;
            B = b_in;
            #10;                     // let outputs settle
            expected = a_in - b_in;

            if ( (diff === expected) &&
                 (gt   === (a_in >  b_in)) &&
                 (eq   === (a_in == b_in)) &&
                 (lt   === (a_in <  b_in)) ) begin
                pass_count = pass_count + 1;
                $display("PASS [%0s] A=%0d B=%0d -> diff=%0d | gt=%b eq=%b lt=%b",
                          label, A, B, diff, gt, eq, lt);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL [%0s] A=%0d B=%0d -> diff=%0d (expected %0d) | gt=%b eq=%b lt=%b",
                          label, A, B, diff, expected, gt, eq, lt);
            end
        end
    endtask

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, tb_signed_subtractor_3bit);

        pass_count = 0;
        fail_count = 0;
        A = 0; B = 0;
        #10;

        $display("---- Case 1: A > B ----");
        apply_and_check( 3, 1, "A>B");    //  3 -  1 =  2
        apply_and_check( 2,-3, "A>B");    //  2 - -3 =  5
        apply_and_check( 3,-4, "A>B");    //  3 - -4 =  7 (maximum)

        $display("---- Case 2: A = B ----");
        apply_and_check( 2, 2, "A=B");    //  0
        apply_and_check(-3,-3, "A=B");    //  0
        apply_and_check( 0, 0, "A=B");    //  0

        $display("---- Case 3: A < B ----");
        apply_and_check( 1, 3, "A<B");    //  1 -  3 = -2
        apply_and_check(-2, 1, "A<B");    // -2 -  1 = -3
        apply_and_check(-4, 3, "A<B");    // -4 -  3 = -7 (minimum)

        $display("---- Exhaustive test: all 64 combinations ----");
        for (i = -4; i <= 3; i = i + 1)
            for (j = -4; j <= 3; j = j + 1)
                apply_and_check(i[2:0], j[2:0], "ALL");

        $display("=====================================");
        $display("Total PASS = %0d, FAIL = %0d", pass_count, fail_count);
        $display("=====================================");
        $finish;
    end

endmodule