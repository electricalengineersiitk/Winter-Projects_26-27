`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer     errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [3:0] ctrl, input [31:0] x, y,
               input [31:0] exp_res, input exp_zero);
        begin
            alu_ctrl = ctrl; a = x; b = y;
            #5;
            if (result !== exp_res || zero !== exp_zero) begin
                errors = errors + 1;
                $display("FAIL ctrl=%b a=%h b=%h -> result=%h zero=%b (expected %h, %b)",
                         ctrl, x, y, result, zero, exp_res, exp_zero);
            end else
                $display("PASS ctrl=%b a=%h b=%h -> result=%h zero=%b",
                         ctrl, x, y, result, zero);
            end
    endtask

    initial begin
        // ADD
        check(4'b0000, 32'd5,         32'd3,        32'd8,        0);
        check(4'b0000, 32'hFFFFFFFF,  32'd1,        32'd0,        1); // wraparound
        // SUB
        check(4'b0001, 32'd10,        32'd3,        32'd7,        0);
        check(4'b0001, 32'd7,         32'd7,        32'd0,        1); // equal operands
        // AND / OR / XOR
        check(4'b0010, 32'hF0F0F0F0,  32'hFF00FF00, 32'hF000F000, 0);
        check(4'b0011, 32'hF0F0F0F0,  32'h0F0F0F0F, 32'hFFFFFFFF, 0);
        check(4'b0100, 32'hAAAAAAAA,  32'hFFFFFFFF, 32'h55555555, 0);
        check(4'b0100, 32'h12345678,  32'h12345678, 32'd0,        1);
        // SLL
        check(4'b0101, 32'd1,         32'd4,        32'd16,       0);
        check(4'b0101, 32'd1,         32'h24,       32'd16,       0); // only low 5 bits (=4)
        check(4'b0101, 32'd1,         32'd31,       32'h80000000, 0);
        // SRL
        check(4'b0110, 32'h80000000,  32'd4,        32'h08000000, 0);
        check(4'b0110, 32'hFFFFFFFF,  32'h3F,       32'd1,        0); //  b[4:0] = 31
        // SRA
        check(4'b0111, 32'h80000000,  32'd4,        32'hF8000000, 0); // negative operand
        check(4'b0111, 32'hFFFFFFF0,  32'h24,       32'hFFFFFFFF, 0); // negative, low 5 bits
        check(4'b0111, 32'h40000000,  32'd4,        32'h04000000, 0); // positive
        // SLT (signed)
        check(4'b1000, 32'hFFFFFFFF,  32'd1,        32'd1,        0); // -1 < +1
        check(4'b1000, 32'd1,         32'hFFFFFFFF, 32'd0,        1); // +1 < -1 false
        check(4'b1000, 32'd5,         32'd5,        32'd0,        1);
        // SLTU (unsigned)
        check(4'b1001, 32'hFFFFFFFF,  32'd1,        32'd0,        1); // 0xFFFFFFFF < 1 false
        check(4'b1001, 32'd1,         32'hFFFFFFFF, 32'd1,        0);
        // Unsupported codes
        check(4'b1010, 32'h12345678,  32'h9ABCDEF0, 32'd0,        1);
        check(4'b1111, 32'hFFFFFFFF,  32'hFFFFFFFF, 32'd0,        1);

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);
    end
endmodule