`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg   [3:0] alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer     checks;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check;
        input [3:0]  ctrl;
        input [31:0] lhs;
        input [31:0] rhs;
        input [31:0] expected;
        input        expected_zero;
        input [160*8-1:0] label;
        begin
            alu_ctrl = ctrl;
            a = lhs;
            b = rhs;
            #1;
            checks = checks + 1;
            if (result !== expected || zero !== expected_zero) begin
                $display("FAIL %0s: ctrl=%b a=%h b=%h result=%h (expected %h) zero=%b (expected %b)",
                         label, ctrl, lhs, rhs, result, expected, zero, expected_zero);
                $fatal(1);
            end
            $display("PASS %0s: result=%h zero=%b", label, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        checks = 0;
        a = 0;
        b = 0;
        alu_ctrl = 0;

        check(4'b0000, 32'h7fffffff, 32'h00000001, 32'h80000000, 1'b0, "ADD");
        check(4'b0001, 32'h12345678, 32'h12345678, 32'h00000000, 1'b1, "SUB equal operands");
        check(4'b0010, 32'hf0f00ff0, 32'h0ff0ffff, 32'h00f00ff0, 1'b0, "AND");
        check(4'b0011, 32'hf000000f, 32'h00ff00f0, 32'hf0ff00ff, 1'b0, "OR");
        check(4'b0100, 32'haaaa5555, 32'hffff0000, 32'h55555555, 1'b0, "XOR");
        check(4'b0101, 32'h00000001, 32'h00000124, 32'h00000010, 1'b0, "SLL uses b[4:0]");
        check(4'b0110, 32'h80000000, 32'h00000004, 32'h08000000, 1'b0, "SRL");
        check(4'b0111, 32'hf0000000, 32'h00000004, 32'hff000000, 1'b0, "SRA negative operand");
        check(4'b1000, 32'hffffffff, 32'h00000001, 32'h00000001, 1'b0, "SLT signed -1 < +1");
        check(4'b1001, 32'hffffffff, 32'h00000001, 32'h00000000, 1'b1, "SLTU unsigned -1 < +1");
        check(4'b1010, 32'h12345678, 32'habcdef01, 32'h00000000, 1'b1, "unsupported control");

        $display("ALU testbench passed %0d checks.", checks);
        $finish;
    end
endmodule
