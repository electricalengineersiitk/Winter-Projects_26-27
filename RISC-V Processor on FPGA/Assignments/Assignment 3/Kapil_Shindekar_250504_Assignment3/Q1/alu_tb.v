`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    integer pass_count;
    integer fail_count;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    task check;
        input [31:0]  in_a;
        input [31:0]  in_b;
        input [3:0]   in_ctrl;
        input [31:0]  exp_result;
        input         exp_zero;
        input [127:0] label;
        begin
            a = in_a;
            b = in_b;
            alu_ctrl = in_ctrl;
            #10;
            if (result === exp_result && zero === exp_zero) begin
                pass_count = pass_count + 1;
                $display("PASS | %0t | %-16s | ctrl=%b | a=%h b=%h | res=%h zero=%b",
                         $time, label, alu_ctrl, a, b, result, zero);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL | %0t | %-16s | ctrl=%b | a=%h b=%h | res=%h (exp %h) zero=%b (exp %b)",
                         $time, label, alu_ctrl, a, b, result, exp_result, zero, exp_zero);
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        $timeformat(-9, 0, " ns", 6);

        pass_count = 0;
        fail_count = 0;

        // Basic arithmetic and logic operations
        check(32'd15,        32'd10,        4'b0000, 32'd25,        1'b0, "ADD");
        check(32'd15,        32'd10,        4'b0001, 32'd5,         1'b0, "SUB");
        check(32'd42,        32'd42,        4'b0001, 32'd0,         1'b1, "SUB equal/zero");
        check(32'hF0F0_AA55, 32'h0FF0_0F0F, 4'b0010, 32'h00F0_0A05, 1'b0, "AND");
        check(32'hF0F0_AA55, 32'h0FF0_0F0F, 4'b0011, 32'hFFF0_AF5F, 1'b0, "OR");
        check(32'hF0F0_AA55, 32'h0FF0_0F0F, 4'b0100, 32'hFF00_A55A, 1'b0, "XOR");

        // Shift operations (including b >= 32 to verify only b[4:0] is used)
        check(32'h0000_0005, 32'd4,         4'b0101, 32'h0000_0050, 1'b0, "SLL by 4");
        check(32'h0000_0003, 32'd34,        4'b0101, 32'h0000_000C, 1'b0, "SLL b=34 (sh=2)");
        check(32'h8000_0000, 32'd4,         4'b0110, 32'h0800_0000, 1'b0, "SRL by 4");
        check(32'h0000_00F0, 32'd33,        4'b0110, 32'h0000_0078, 1'b0, "SRL b=33 (sh=1)");
        check(32'h8000_0000, 32'd4,         4'b0111, 32'hF800_0000, 1'b0, "SRA neg by 4");
        check(32'hFFFF_FFF0, 32'd2,         4'b0111, 32'hFFFF_FFFC, 1'b0, "SRA -16 by 2");
        check(32'hFFFF_FF00, 32'd36,        4'b0111, 32'hFFFF_FFF0, 1'b0, "SRA b=36 (sh=4)");
        check(32'h0000_00F0, 32'd2,         4'b0111, 32'h0000_003C, 1'b0, "SRA pos by 2");

        // Signed vs unsigned comparison (-1 vs +1)
        check(32'hFFFF_FFFF, 32'd1,         4'b1000, 32'd1,         1'b0, "SLT -1 < +1");
        check(32'd1,         32'hFFFF_FFFF, 4'b1000, 32'd0,         1'b1, "SLT +1 < -1");
        check(32'hFFFF_FFFF, 32'd1,         4'b1001, 32'd0,         1'b1, "SLTU -1 < +1");
        check(32'd1,         32'hFFFF_FFFF, 4'b1001, 32'd1,         1'b0, "SLTU +1 < -1");

        // Unsupported control codes
        check(32'h1234_5678, 32'h9ABC_DEF0, 4'b1010, 32'd0,         1'b1, "UNSUP 1010");
        check(32'h1234_5678, 32'h9ABC_DEF0, 4'b1111, 32'd0,         1'b1, "UNSUP 1111");

        $display("Summary: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end
endmodule
