`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer errors = 0;
    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));
    task check(input [31:0] ea, input [31:0] eb, input [3:0] ctrl,
               input [31:0] exp_res, input exp_zero, input [8*24-1:0] name);
        begin
            a = ea; b = eb; alu_ctrl = ctrl;
            #10;
            if (result !== exp_res || zero !== exp_zero) begin
                errors = errors + 1;
                $display("FAIL %-24s a=%h b=%h ctrl=%b -> res=%h zero=%b (exp %h, %b)",
                         name, a, b, ctrl, result, zero, exp_res, exp_zero);
            end else
                $display("PASS %-24s a=%h b=%h ctrl=%b -> res=%h zero=%b",
                         name, a, b, ctrl, result, zero);
        end
    endtask
    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        check(32'd10, 32'd20, 4'b0000, 32'd30, 0, "ADD 10+20");
        check(32'hFFFFFFFF, 32'd1, 4'b0000, 32'd0, 1, "ADD overflow wrap -> 0");
        check(32'd30, 32'd10, 4'b0001, 32'd20, 0, "SUB 30-10");
        check(32'h12345678, 32'h12345678, 4'b0001, 32'd0, 1, "SUB equal -> zero=1");
        check(32'd5, 32'd10, 4'b0001, 32'hFFFFFFFB, 0, "SUB negative result");
        check(32'hF0F0F0F0, 32'hFF00FF00, 4'b0010, 32'hF000F000, 0, "AND");
        check(32'hF0F0F0F0, 32'h0F0F0F0F, 4'b0010, 32'd0, 1, "AND -> zero=1");
        check(32'hF0F0F0F0, 32'h0F0F0F0F, 4'b0011, 32'hFFFFFFFF, 0, "OR");
        check(32'hAAAAAAAA, 32'hFFFF0000, 4'b0100, 32'h5555AAAA, 0, "XOR");
        check(32'hDEADBEEF, 32'hDEADBEEF, 4'b0100, 32'd0, 1, "XOR same -> zero=1");
        check(32'h00000001, 32'd4,  4'b0101, 32'h00000010, 0, "SLL by 4");
        check(32'h00000001, 32'd31, 4'b0101, 32'h80000000, 0, "SLL by 31");
        check(32'h00000001, 32'd33, 4'b0101, 32'h00000002, 0, "SLL by 33");
        check(32'h80000000, 32'd4,  4'b0110, 32'h08000000, 0, "SRL by 4");
        check(32'hFFFFFFFF, 32'd31, 4'b0110, 32'h00000001, 0, "SRL by 31");
        check(32'h80000000, 32'd4,  4'b0111, 32'hF8000000, 0, "SRA neg by 4");
        check(32'hFFFFFFF0, 32'd2,  4'b0111, 32'hFFFFFFFC, 0, "SRA -16 by 2");
        check(32'hFFFFFFFF, 32'd31, 4'b0111, 32'hFFFFFFFF, 0, "SRA -1 by 31");
        check(32'h40000000, 32'd4,  4'b0111, 32'h04000000, 0, "SRA positive by 4");
        check(32'h80000000, 32'h00000024, 4'b0111, 32'hF8000000, 0, "SRA upper bits ignored");
        check(32'hFFFFFFFF, 32'd1, 4'b1000, 32'd1, 0, "SLT  -1 < 1  = 1");
        check(32'hFFFFFFFF, 32'd1, 4'b1001, 32'd0, 1, "SLTU 0xFFFFFFFF<1 = 0");
        check(32'd1, 32'hFFFFFFFF, 4'b1000, 32'd0, 1, "SLT  1 < -1  = 0");
        check(32'd1, 32'hFFFFFFFF, 4'b1001, 32'd1, 0, "SLTU 1 < 0xFFFFFFFF = 1");
        check(32'd7, 32'd7, 4'b1000, 32'd0, 1, "SLT equal = 0");
        check(32'd7, 32'd7, 4'b1001, 32'd0, 1, "SLTU equal = 0");
        check(32'h12345678, 32'h9ABCDEF0, 4'b1010, 32'd0, 1, "Unsupported 1010");
        check(32'h12345678, 32'h9ABCDEF0, 4'b1111, 32'd0, 1, "Unsupported 1111");
        if (errors == 0) $display("\nALL ALU TESTS PASSED");
        else             $display("\n%0d ALU TEST(S) FAILED", errors);
        $finish;
    end
endmodule
