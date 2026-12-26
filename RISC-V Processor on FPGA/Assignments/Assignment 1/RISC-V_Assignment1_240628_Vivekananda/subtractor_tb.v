`timescale 1ns/1ps

module subtractor_tb;
    reg signed [2:0] a, b;
    wire signed [2:0] difference;
    wire overflow;
    integer a_value, b_value;
    integer case_number;

    subtractor dut (
        .a(a), .b(b), .difference(difference), .overflow(overflow)
    );

    task check;
        input integer operand_a, operand_b;
        integer exact;
        reg expected_overflow;
        begin
            a = operand_a[2:0];
            b = operand_b[2:0];
            exact = operand_a - operand_b;
            expected_overflow = (exact < -4) || (exact > 3);
            case_number = case_number + 1;
            #5;
            if (difference !== exact[2:0] || overflow !== expected_overflow)
                $fatal(1, "%0d - %0d: got %0d (overflow %b), expected bits %b (overflow %b)",
                       a, b, difference, overflow, exact[2:0], expected_overflow);
        end
    endtask

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(1, subtractor_tb);
        $dumpvars(0, dut.exact_difference);
        case_number = 0;

        // Start with the required comparisons and one overflow in each direction.
        check( 3,  1);
        check(-2, -2);
        check(-3, -1);
        check( 3, -4);
        check(-4,  3);

        for (a_value = -4; a_value <= 3; a_value = a_value + 1)
            for (b_value = -4; b_value <= 3; b_value = b_value + 1)
                check(a_value, b_value);

        $display("PASS: %0d subtractor checks, including all 64 input pairs", case_number);
        $finish;
    end
endmodule
