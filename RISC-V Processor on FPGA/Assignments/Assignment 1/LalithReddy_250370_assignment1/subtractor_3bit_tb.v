`timescale 1ns/1ps
module subtractor_3bit_tb;
    reg  signed [2:0] A, B;
    wire signed [2:0] diff;
    wire overflow, gt, eq, lt;

    subtractor_3bit uut (.A(A), .B(B), .diff(diff), .overflow(overflow),
                         .gt(gt), .eq(eq), .lt(lt));

    integer i, j, errors;
    reg signed [3:0] expected;

    initial begin
        $dumpfile("subtractor_3bit.vcd");
        $dumpvars(0, subtractor_3bit_tb);
        errors = 0;

        // ---- Directed test cases ----
        // A > B
        A = 3'sd3;  B = 3'sd1;  #10; $display("A>B : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        A = 3'sd2;  B = -3'sd1; #10; $display("A>B : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        // A = B
        A = -3'sd2; B = -3'sd2; #10; $display("A=B : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        A = 3'sd0;  B = 3'sd0;  #10; $display("A=B : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        // A < B
        A = 3'sd1;  B = 3'sd3;  #10; $display("A<B : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        A = -3'sd3; B = -3'sd1; #10; $display("A<B : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        // Overflow cases
        A = 3'sd3;  B = -3'sd4; #10; $display("OVF : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);
        A = -3'sd4; B = 3'sd3;  #10; $display("OVF : %0d - %0d = %0d  ov=%b gt=%b eq=%b lt=%b", A, B, diff, overflow, gt, eq, lt);

        // ---- Exhaustive self-check (all 64 combinations) ----
        for (i = -4; i <= 3; i = i + 1)
            for (j = -4; j <= 3; j = j + 1) begin
                A = i; B = j; #5;
                expected = i - j;
                if (diff !== expected[2:0] ||
                    overflow !== (expected < -4 || expected > 3) ||
                    gt !== (i > j) || eq !== (i == j) || lt !== (i < j)) begin
                    errors = errors + 1;
                    $display("ERROR: A=%0d B=%0d diff=%0d ov=%b", i, j, diff, overflow);
                end
            end

        if (errors == 0) $display("ALL 64 TESTS PASSED");
        else             $display("%0d ERRORS", errors);
        $finish;
    end
endmodule
