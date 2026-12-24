`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire zero;
    integer errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [3:0] ctrl, input [31:0] x, y, input [31:0] exp_res, input exp_zero);
        begin
            alu_ctrl = ctrl; a = x; b = y; #10;
            if (result !== exp_res || zero !== exp_zero) begin
                errors = errors + 1;
                $display("FAIL ctrl=%b a=%h b=%h -> result=%h zero=%b (exp %h, %b)",
                         ctrl, x, y, result, zero, exp_res, exp_zero);
            end else
                $display("PASS ctrl=%b a=%h b=%h -> result=%h zero=%b", ctrl, x, y, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        check(4'b0000, 32'd10,         32'd20,        32'd30,        1'b0); // ADD
        check(4'b0000, 32'hFFFFFFFF,   32'd1,         32'd0,         1'b1); // ADD wrap -> 0
        check(4'b0001, 32'd50,         32'd20,        32'd30,        1'b0); // SUB
        check(4'b0001, 32'd77,         32'd77,        32'd0,         1'b1); // SUB equal
        check(4'b0010, 32'hF0F0F0F0,   32'h0FF00FF0,  32'h00F000F0,  1'b0); // AND
        check(4'b0011, 32'hF0F0F0F0,   32'h0FF00FF0,  32'hFFF0FFF0,  1'b0); // OR
        check(4'b0100, 32'hAAAAAAAA,   32'h55555555,  32'hFFFFFFFF,  1'b0); // XOR
        check(4'b0100, 32'h12345678,   32'h12345678,  32'd0,         1'b1); // XOR same
        check(4'b0101, 32'h00000001,   32'd4,         32'h00000010,  1'b0); // SLL
        check(4'b0101, 32'h00000001,   32'hFFFFFFE3,  32'h00000008,  1'b0); // SLL, only b[4:0]=3
        check(4'b0110, 32'h80000000,   32'd4,         32'h08000000,  1'b0); // SRL
        check(4'b0111, 32'h80000000,   32'd4,         32'hF8000000,  1'b0); // SRA negative
        check(4'b0111, 32'hFFFFFFF0,   32'd2,         32'hFFFFFFFC,  1'b0); // SRA negative
        check(4'b0111, 32'h40000000,   32'd4,         32'h04000000,  1'b0); // SRA positive
        check(4'b1000, 32'hFFFFFFFF,   32'd1,         32'd1,         1'b0); // SLT  -1 < 1
        check(4'b1001, 32'hFFFFFFFF,   32'd1,         32'd0,         1'b1); // SLTU big > 1
        check(4'b1000, 32'd1,          32'hFFFFFFFF,  32'd0,         1'b1); // SLT  1 < -1 false
        check(4'b1001, 32'd1,          32'hFFFFFFFF,  32'd1,         1'b0); // SLTU 1 < big
        check(4'b1010, 32'd5,          32'd5,         32'd0,         1'b1); // unsupported
        check(4'b1111, 32'hFFFFFFFF,   32'hFFFFFFFF,  32'd0,         1'b1); // unsupported
        if (errors == 0) $display("ALL ALU TESTS PASSED");
        else             $display("%0d ALU TESTS FAILED", errors);
        $finish;
    end
endmodule