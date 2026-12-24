`timescale 1ns/1ps
module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;
    integer errors;
    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));
    task check(input [255:0] name, input [3:0] ctrl,
               input [31:0] ia, input [31:0] ib, input [31:0] expected);
        begin
            alu_ctrl = ctrl; a = ia; b = ib;
            #10;
            if (result !== expected || zero !== (expected == 32'd0)) begin
                errors = errors + 1;
                $display("FAIL %0s: result=%h expected=%h zero=%b", name, result, expected, zero);
            end else $display("PASS %0s: result=%h zero=%b", name, result, zero);
        end
    endtask
    initial begin
        $dumpfile("alu.vcd"); $dumpvars(0, alu_tb); errors = 0;
        check("ADD", 0, 15, 27, 42);
        check("ADD overflow", 0, 32'hFFFFFFFF, 1, 0);
        check("SUB", 1, 50, 8, 42);
        check("SUB equal", 1, 32'hDEADBEEF, 32'hDEADBEEF, 0);
        check("AND", 2, 32'hF0F0F0F0, 32'h0FF00FF0, 32'h00F000F0);
        check("OR", 3, 32'hF0F0F0F0, 32'h0F0F0F0F, 32'hFFFFFFFF);
        check("XOR", 4, 32'hAAAAAAAA, 32'hFFFF0000, 32'h5555AAAA);
        check("XOR equal", 4, 32'h12345678, 32'h12345678, 0);
        check("SLL", 5, 1, 4, 16);
        check("SLL low five", 5, 1, 32'h25, 32);
        check("SRL", 6, 32'h80000000, 4, 32'h08000000);
        check("SRA negative", 7, 32'h80000000, 4, 32'hF8000000);
        check("SRA -16", 7, 32'hFFFFFFF0, 2, 32'hFFFFFFFC);
        check("SRA positive", 7, 32'h40000000, 4, 32'h04000000);
        check("SLT -1 < 1", 8, 32'hFFFFFFFF, 1, 1);
        check("SLT 1 < -1", 8, 1, 32'hFFFFFFFF, 0);
        check("SLTU -1 < 1", 9, 32'hFFFFFFFF, 1, 0);
        check("SLTU 1 < -1", 9, 1, 32'hFFFFFFFF, 1);
        check("Unsupported 10", 10, 32'h12345678, 32'hFFFF, 0);
        check("Unsupported 15", 15, 32'hFFFFFFFF, 32'hFFFFFFFF, 0);
        if (errors == 0) $display("ALL ALU TESTS PASSED");
        else $fatal(1, "ALU TESTS FAILED: %0d", errors);
        $finish;
    end
endmodule
