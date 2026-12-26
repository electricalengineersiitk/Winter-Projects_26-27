`timescale 1ns/1ps
`include "alu.v"

module alu_tb();
    reg [31:0]a;
    reg [31:0]b;
    reg [3:0]alu_ctrl;
    wire [31:0]result;
    wire zero;

    alu TEST(.a(a),.b(b),.alu_ctrl(alu_ctrl),.result(result),.zero(zero));

    integer n;
    integer c;
    integer errors = 0;
    reg signed [31:0] exp_r;

    task check_add(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0000;
            a = x;
            b = y;
            #1;
            if (result !== (a + b) || zero !== ((a + b) == 32'd0)) begin
                errors = errors + 1;
                $display("ADDITION FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a + b), zero);
            end
        end
    endtask

    task check_sub(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0001;
            a = x;
            b = y;
            #1;
            if (result !== (a - b) || zero !== ((a - b) == 32'd0)) begin
                errors = errors + 1;
                $display("SUBTRACTION FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a - b), zero);
            end
        end
    endtask

    task check_and(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0010;
            a = x;
            b = y;
            #1;
            if (result !== (a & b) || zero !== ((a & b) == 32'd0)) begin
                errors = errors + 1;
                $display("AND FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a & b), zero);
            end
        end
    endtask

    task check_or(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0011;
            a = x;
            b = y;
            #1;
            if (result !== (a | b) || zero !== ((a | b) == 32'd0)) begin
                errors = errors + 1;
                $display("OR FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a | b), zero);
            end
        end
    endtask

    task check_xor(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0100;
            a = x;
            b = y;
            #1;
            if (result !== (a ^ b) || zero !== ((a ^ b) == 32'd0)) begin
                errors = errors + 1;
                $display("XOR FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a ^ b), zero);
            end
        end
    endtask

    task check_sll(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0101;
            a = x;
            b = y;
            #1;
            if (result !== (a << b[4:0]) || zero !== ((a << b[4:0]) == 32'd0)) begin
                errors = errors + 1;
                $display("SLL FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a << b[4:0]), zero);
            end
        end
    endtask

    task check_srl(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0110;
            a = x;
            b = y;
            #1;
            if (result !== (a >> b[4:0]) || zero !== ((a >> b[4:0]) == 32'd0)) begin
                errors = errors + 1;
                $display("SRL FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, (a >> b[4:0]), zero);
            end
        end
    endtask

    task check_sra(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b0111;
            a = x;
            b = y;
            #1;
            exp_r = $signed(a) >>> b[4:0];
            if (result !== exp_r || zero !== (exp_r == 32'd0)) begin
                errors = errors + 1;
                $display("SRA FAIL: a=%h b=%h result=%h expected=%h zero=%b",a, b, result, exp_r, zero);
            end
        end
    endtask

    task check_slt(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b1000;
            a = x;
            b = y;
            #1;
            if (result !== (($signed(a) < $signed(b)) ? 32'd1 : 32'd0) ||
                zero !== ((($signed(a) < $signed(b)) ? 32'd1 : 32'd0) == 32'd0)) begin
                errors = errors + 1;
                $display("SLT FAIL: a=%h b=%h result=%h zero=%b",a, b, result, zero);
            end
        end
    endtask

    task check_sltu(input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = 4'b1001;
            a = x;
            b = y;
            #1;
            if (result !== ((a < b) ? 32'd1 : 32'd0) || zero !== (((a < b) ? 32'd1 : 32'd0) == 32'd0)) begin
                errors = errors + 1;
                $display("SLTU FAIL: a=%h b=%h result=%h zero=%b",a, b, result, zero);
            end
        end
    endtask

    task check_invalid(input [3:0] ctrl, input [31:0] x, input [31:0] y);
        begin
            alu_ctrl = ctrl;
            a = x;
            b = y;
            #1;
            if (result !== 32'd0 || zero !== 1'b1) begin
                errors = errors + 1;
                $display("INVALID CODE FAIL: ctrl=%b a=%h b=%h result=%h zero=%b",ctrl, a, b, result, zero);
            end
        end
    endtask

    initial begin
        $dumpfile("alu_tb.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        for (n = 0; n < 5000; n = n + 1)
            check_add($random, $random);
        check_add(32'h7FFFFFFF, 32'h00000001);   
        check_add(32'h00000001, 32'hFFFFFFFF);   
        check_add(32'h00000000, 32'h00000000);
        check_add(32'hFFFFFFFF, 32'hFFFFFFFF);
        $display("Done testing Addition");

        // SUB
        for (n = 0; n < 5000; n = n + 1)
            check_sub($random, $random);
        check_sub(32'h00000005, 32'h00000005);   
        check_sub(32'hFFFFFFFF, 32'hFFFFFFFF);   
        check_sub(32'h00000000, 32'h00000001);  
        check_sub(32'h80000000, 32'h00000001);
        check_sub(32'h00000000, 32'h00000000);
        $display("Done testing Subtraction");

        // AND
        for (n = 0; n < 5000; n = n + 1)
            check_and($random, $random);
        check_and(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_and(32'h00000000, 32'hFFFFFFFF);
        check_and(32'hF0F0F0F0, 32'h0FF0FF00);
        check_and(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_and(32'h00000000, 32'h00000000);
        $display("Done testing AND");

        // OR
        for (n = 0; n < 5000; n = n + 1)
            check_or($random, $random);
        check_or(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_or(32'h00000000, 32'hFFFFFFFF);
        check_or(32'hF0F0F0F0, 32'h0FF0FF00);
        check_or(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_or(32'h00000000, 32'h00000000);
        $display("Done testing OR");

        // XOR
        for (n = 0; n < 5000; n = n + 1)
            check_xor($random, $random);
        check_xor(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_xor(32'h00000000, 32'hFFFFFFFF);
        check_xor(32'hF0F0F0F0, 32'h0FF0FF00);
        check_xor(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_xor(32'h00000000, 32'h00000000);
        $display("Done testing XOR");

        // SLL
        for (n = 0; n < 5000; n = n + 1)
            check_sll($random, $random);
        check_sll(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_sll(32'h00000000, 32'hFFFFFFFF);
        check_sll(32'hF0F0F0F0, 32'h0FF0FF00);
        check_sll(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_sll(32'h00000000, 32'h00000000);
        check_sll(32'h00000001, 32'hFFFFFFE3);   
        check_sll(32'h00000001, 32'h0000001F);   
        $display("Done testing SLL");

        // SRL
        for (n = 0; n < 5000; n = n + 1)
            check_srl($random, $random);
        check_srl(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_srl(32'h00000000, 32'hFFFFFFFF);
        check_srl(32'hF0F0F0F0, 32'h0FF0FF00);
        check_srl(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_srl(32'h00000000, 32'h00000000);
        check_srl(32'h80000000, 32'hFFFFFFE3);   
        check_srl(32'h80000000, 32'h0000001F);
        $display("Done testing SRL");

        // SRA
        for (n = 0; n < 5000; n = n + 1)
            check_sra($random, $random);
        check_sra(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_sra(32'h00000000, 32'hFFFFFFFF);
        check_sra(32'hF0F0F0F0, 32'h0FF0FF00);
        check_sra(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_sra(32'h00000000, 32'h00000000);
        check_sra(32'h80000000, 32'h00000001);   
        check_sra(32'h80000000, 32'h00000004);
        check_sra(32'h80000000, 32'h0000001F);   
        check_sra(32'hFFFFFFF8, 32'h00000001);
        check_sra(32'h80000000, 32'hFFFFFFE3);   
        check_sra(32'h7FFFFFFF, 32'h0000001F);   
        $display("Done testing SRA");

        // SLT
        for (n = 0; n < 5000; n = n + 1)
            check_slt($random, $random);
        check_slt(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_slt(32'h00000000, 32'hFFFFFFFF);
        check_slt(32'hF0F0F0F0, 32'h0FF0FF00);
        check_slt(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_slt(32'h00000000, 32'h00000000);
        check_slt(32'hFFFFFFFF, 32'h00000001);   
        check_slt(32'h00000001, 32'hFFFFFFFF);   
        $display("Done testing SLT");

        // SLTU
        for (n = 0; n < 5000; n = n + 1)
            check_sltu($random, $random);
        check_sltu(32'hFFFFFFFF, 32'hFFFFFFFF);
        check_sltu(32'h00000000, 32'hFFFFFFFF);
        check_sltu(32'hF0F0F0F0, 32'h0FF0FF00);
        check_sltu(32'hF0F0F0F0, 32'h0F0F0F0F);
        check_sltu(32'h00000000, 32'h00000000);
        check_sltu(32'hFFFFFFFF, 32'h00000001);  
        check_sltu(32'h00000001, 32'hFFFFFFFF);  
        $display("Done testing SLTU");

        // Unsupported control codes 1010 to 1111
        for (c = 10; c < 16; c = c + 1) begin
            check_invalid(c[3:0], $random, $random);
            check_invalid(c[3:0], 32'hFFFFFFFF, 32'hFFFFFFFF);
            check_invalid(c[3:0], 32'h00000000, 32'h00000000);
        end
        $display("Done testing unsupported codes");

        if (errors == 0)
            $display("ALL TESTCASES PASSED");
        else
            $display("TESTS FAILED: %0d errors", errors);
        $finish;
    end

endmodule