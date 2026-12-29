`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [3:0] c, input [31:0] x, input [31:0] y, input [31:0] exp, input exp_zero);
        begin
            alu_ctrl = c; a = x; b = y;
            #10;
            if (result === exp && zero === exp_zero)
                $display("PASS ctrl=%b a=%h b=%h result=%h zero=%b", c, x, y, result, zero);
            else begin
                $display("FAIL ctrl=%b a=%h b=%h result=%h zero=%b expected=%h zero=%b", c, x, y, result, zero, exp, exp_zero);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        check(4'b0000, 32'd15,         32'd10,         32'd25,         1'b0);
        check(4'b0000, 32'hFFFFFFFF,   32'd1,          32'd0,          1'b1);
        check(4'b0001, 32'd20,         32'd7,          32'd13,         1'b0);
        check(4'b0001, 32'd42,         32'd42,         32'd0,          1'b1);
        check(4'b0010, 32'hF0F0F0F0,   32'hFF00FF00,   32'hF000F000,   1'b0);
        check(4'b0011, 32'hF0F0F0F0,   32'h0F0F0F0F,   32'hFFFFFFFF,   1'b0);
        check(4'b0100, 32'hAAAAAAAA,   32'hFFFFFFFF,   32'h55555555,   1'b0);
        check(4'b0101, 32'h00000001,   32'd4,          32'h00000010,   1'b0);
        check(4'b0101, 32'h00000001,   32'd33,         32'h00000002,   1'b0);
        check(4'b0110, 32'h80000000,   32'd4,          32'h08000000,   1'b0);
        check(4'b0111, 32'h80000000,   32'd4,          32'hF8000000,   1'b0);
        check(4'b0111, 32'hFFFFFFF0,   32'd2,          32'hFFFFFFFC,   1'b0);
        check(4'b0111, 32'hFFFFFF00,   32'd36,         32'hFFFFFFF0,   1'b0);
        check(4'b0111, 32'h40000000,   32'd4,          32'h04000000,   1'b0);
        check(4'b1000, 32'hFFFFFFFF,   32'd1,          32'd1,          1'b0);
        check(4'b1001, 32'hFFFFFFFF,   32'd1,          32'd0,          1'b1);
        check(4'b1000, 32'd1,          32'hFFFFFFFF,   32'd0,          1'b1);
        check(4'b1001, 32'd1,          32'hFFFFFFFF,   32'd1,          1'b0);
        check(4'b1111, 32'd5,          32'd3,          32'd0,          1'b1);
        check(4'b1010, 32'd5,          32'd3,          32'd0,          1'b1);

        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
