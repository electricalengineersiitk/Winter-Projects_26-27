// Assignment 3 - Q1: ALU testbench (self-checking)
// Suchir Ravva, 251084
`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    integer tests = 0;
    integer fails = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    // apply inputs, wait one step, then compare result and zero flag
    task check(input [8*40:1] name, input [3:0] ctrl,
               input [31:0] ta, input [31:0] tb,
               input [31:0] exp_result, input exp_zero);
        begin
            alu_ctrl = ctrl; a = ta; b = tb;
            #10;
            tests = tests + 1;
            if (result === exp_result && zero === exp_zero) begin
                $display("PASS: %-40s ctrl=%b a=%h b=%h -> result=%h zero=%b",
                         name, alu_ctrl, a, b, result, zero);
            end else begin
                fails = fails + 1;
                $display("FAIL: %-40s ctrl=%b a=%h b=%h -> result=%h zero=%b (expected %h, %b)",
                         name, alu_ctrl, a, b, result, zero, exp_result, exp_zero);
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        //                                          ctrl     a              b              expected result  exp zero
        check("ADD 10 + 5 = 15",                    4'b0000, 32'd10,        32'd5,         32'd15,          1'b0);
        check("SUB 15 - 6 = 9",                     4'b0001, 32'd15,        32'd6,         32'd9,           1'b0);
        check("SUB 42 - 42 = 0 (zero flag)",        4'b0001, 32'd42,        32'd42,        32'd0,           1'b1);
        check("AND F0F000FF & 0FF00F0F",            4'b0010, 32'hF0F0_00FF, 32'h0FF0_0F0F, 32'h00F0_000F,   1'b0);
        check("OR  F0F000FF | 0FF00F0F",            4'b0011, 32'hF0F0_00FF, 32'h0FF0_0F0F, 32'hFFF0_0FFF,   1'b0);
        check("XOR F0F000FF ^ 0FF00F0F",            4'b0100, 32'hF0F0_00FF, 32'h0FF0_0F0F, 32'hFF00_0FF0,   1'b0);
        check("SLL 1 << 36 (b[4:0] = 4) = 16",      4'b0101, 32'h0000_0001, 32'h0000_0024, 32'h0000_0010,   1'b0);
        check("SRL 80000010 >> 36 (b[4:0] = 4)",    4'b0110, 32'h8000_0010, 32'h0000_0024, 32'h0800_0001,   1'b0);
        check("SRA -16 >>> 34 (b[4:0] = 2) = -4",   4'b0111, 32'hFFFF_FFF0, 32'h0000_0022, 32'hFFFF_FFFC,   1'b0);
        check("SLT  signed  -1 < +1 -> 1",          4'b1000, 32'hFFFF_FFFF, 32'd1,         32'd1,           1'b0);
        check("SLTU unsigned -1 < +1 -> 0",         4'b1001, 32'hFFFF_FFFF, 32'd1,         32'd0,           1'b1);
        check("Unsupported ctrl 1111 -> 0",         4'b1111, 32'd5,         32'd7,         32'd0,           1'b1);

        #10;
        $display("--------------------------------------------------------------");
        $display("ALU testbench: %0d tests, %0d passed, %0d failed", tests, tests - fails, fails);
        if (fails == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
