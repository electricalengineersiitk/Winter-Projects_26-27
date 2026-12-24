`timescale 1ns/1ps
module tb_subtractor3;
    reg  signed [2:0] A, B;
    wire signed [2:0] diff;
    wire              overflow;
    integer errors = 0;

    subtractor3 dut (.A(A), .B(B), .diff(diff), .overflow(overflow));

    
    task run_test(input signed [2:0] a, input signed [2:0] b, input [8*5-1:0] tag);
        integer exp_full;
        reg signed [2:0] exp_diff;
        reg exp_ovf;
        begin
            A = a; B = b; #10;
            exp_full = $signed(a) - $signed(b);         
            exp_ovf  = (exp_full > 3) || (exp_full < -4);
            exp_diff = exp_full[2:0];
            if (diff !== exp_diff || overflow !== exp_ovf) begin
                errors = errors + 1;
                $display("FAIL [%s] A=%0d B=%0d -> diff=%0d ovf=%b (expected %0d, ovf=%b)",
                          tag, A, B, diff, overflow, exp_diff, exp_ovf);
            end else
                $display("PASS [%s] A=%0d B=%0d -> diff=%0d ovf=%b", tag, A, B, diff, overflow);
        end
    endtask

    initial begin
        $dumpfile("subtractor3.vcd");
        $dumpvars(0, tb_subtractor3);

        // A > B
        run_test( 3,  1, "A>B ");   //  2
        run_test( 2, -1, "A>B ");   //  3
        run_test(-1, -3, "A>B ");   //  2
        run_test( 3, -1, "A>B ");   //  4 -> overflow

        // A = B
        run_test( 0,  0, "A=B ");   //  0
        run_test( 2,  2, "A=B ");   //  0
        run_test(-3, -3, "A=B ");   //  0

        // A < B
        run_test( 1,  3, "A<B ");   // -2
        run_test(-1,  2, "A<B ");   // -3
        run_test(-3,  2, "A<B ");   // -5 -> overflow

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        #10 $finish;
    end
endmodule
