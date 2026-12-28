`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer errors = 0, tests = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [3:0] ctrl, input [31:0] ia, ib, input [31:0] exp,
               input [8*22-1:0] name);
        begin
            alu_ctrl = ctrl; a = ia; b = ib;
            #10;
            tests = tests + 1;
            if (result !== exp || zero !== (exp == 32'd0)) begin
                errors = errors + 1;
                $display("FAIL %0s: ctrl=%b a=%h b=%h result=%h (exp %h) zero=%b",
                         name, ctrl, ia, ib, result, exp, zero);
            end else
                $display("PASS %0s: ctrl=%b a=%h b=%h result=%h zero=%b",
                         name, ctrl, ia, ib, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        check(4'b0000, 32'd5,          32'd7,          32'd12,         "ADD 5+7");
        check(4'b0000, 32'hFFFFFFFF,   32'd1,          32'd0,          "ADD wrap to zero");
        // SUB
        check(4'b0001, 32'd10,         32'd3,          32'd7,          "SUB 10-3");
        check(4'b0001, 32'h12345678,   32'h12345678,   32'd0,          "SUB equal (zero=1)");
        check(4'b0001, 32'd3,          32'd10,         32'hFFFFFFF9,   "SUB negative result");
        // AND / OR / XOR
        check(4'b0010, 32'hF0F0F0F0,   32'hFF00FF00,   32'hF000F000,   "AND");
        check(4'b0011, 32'hF0F0F0F0,   32'hFF00FF00,   32'hFFF0FFF0,   "OR");
        check(4'b0100, 32'hF0F0F0F0,   32'hFF00FF00,   32'h0FF00FF0,   "XOR");
        check(4'b0100, 32'hA5A5A5A5,   32'hA5A5A5A5,   32'd0,          "XOR same (zero=1)");
        // SLL
        check(4'b0101, 32'd1,          32'd4,          32'h00000010,   "SLL 1<<4");
        check(4'b0101, 32'd1,          32'd36,         32'h00000010,   "SLL uses b[4:0] (36->4)");
        check(4'b0101, 32'd1,          32'd31,         32'h80000000,   "SLL 1<<31");
        // SRL
        check(4'b0110, 32'h80000000,   32'd4,          32'h08000000,   "SRL logical");
        check(4'b0110, 32'h80000000,   32'd36,         32'h08000000,   "SRL uses b[4:0]");
        // SRA
        check(4'b0111, 32'h80000000,   32'd4,          32'hF8000000,   "SRA negative");
        check(4'b0111, 32'hFFFFFFF0,   32'd2,          32'hFFFFFFFC,   "SRA -16>>>2 = -4");
        check(4'b0111, 32'h40000000,   32'd4,          32'h04000000,   "SRA positive");
        check(4'b0111, 32'h80000000,   32'd36,         32'hF8000000,   "SRA uses b[4:0]");
        // SLT (signed): -1 vs +1
        check(4'b1000, 32'hFFFFFFFF,   32'd1,          32'd1,          "SLT -1 < 1");
        check(4'b1000, 32'd1,          32'hFFFFFFFF,   32'd0,          "SLT 1 < -1");
        check(4'b1000, 32'd7,          32'd7,          32'd0,          "SLT equal");
        // SLTU (unsigned): -1 vs +1
        check(4'b1001, 32'hFFFFFFFF,   32'd1,          32'd0,          "SLTU 0xFFFFFFFF < 1");
        check(4'b1001, 32'd1,          32'hFFFFFFFF,   32'd1,          "SLTU 1 < 0xFFFFFFFF");
        check(4'b1001, 32'd7,          32'd7,          32'd0,          "SLTU equal");
        // Unsupported control codes -> 0
        check(4'b1010, 32'hDEADBEEF,   32'h12345678,   32'd0,          "unsupported 1010");
        check(4'b1111, 32'hFFFFFFFF,   32'hFFFFFFFF,   32'd0,          "unsupported 1111");

        $display("----------------------------------------");
        $display("ALU TB done: %0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
