`timescale 1ns/1ps

module tb_signed_subtractor;
    reg  signed [2:0] a;
    reg  signed [2:0] b;
    wire signed [3:0] difference;
    integer ai;
    integer bi;
    integer errors;

    signed_subtractor dut (
        .a(a),
        .b(b),
        .difference(difference)
    );

    initial begin
        $dumpfile("signed_subtractor.vcd");
        $dumpvars(0, tb_signed_subtractor);
        errors = 0;

        // Explicit cases required by the assignment.
        check_case(3'sd3, 3'sd1); // A > B: 2
        check_case(3'sd2, 3'sd2); // A = B: 0
        check_case(3'sd1, 3'sd3); // A < B: -2

        // Exhaust all 64 signed 3-bit input pairs (-4 through +3).
        for (ai = -4; ai <= 3; ai = ai + 1) begin
            for (bi = -4; bi <= 3; bi = bi + 1) begin
                check_case(ai, bi);
            end
        end

        if (errors == 0)
            $display("PASS: all 64 signed input pairs passed.");
        else
            $display("FAIL: %0d mismatch(es).", errors);

        $finish;
    end

    task check_case;
        input integer av;
        input integer bv;
        integer expected;
        begin
            a = av;
            b = bv;
            expected = av - bv;
            #5;
            if (difference !== expected[3:0]) begin
                $display("ERROR: a=%0d b=%0d got=%0d expected=%0d",
                         a, b, difference, expected);
                errors = errors + 1;
            end
            #5;
        end
    endtask
endmodule
