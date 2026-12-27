`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    // helper signals that only exist to make the waveform readable
    reg  [31:0] expected;      // value the result should have
    reg  [31:0] test_name;     // operation name shown as ASCII in GTKWave
    integer     errors;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        errors = 0;

        // ADD: a=0x00000005  b=0x00000003  expected=0x00000008
        test_name = "ADD "; alu_ctrl = 4'b0000; a = 32'h00000005; b = 32'h00000003; expected = 32'h00000008;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // ADD: a=0xffffffff  b=0x00000001  expected=0x00000000
        test_name = "ADD "; alu_ctrl = 4'b0000; a = 32'hFFFFFFFF; b = 32'h00000001; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SUB: a=0x0000000a  b=0x00000003  expected=0x00000007
        test_name = "SUB "; alu_ctrl = 4'b0001; a = 32'h0000000A; b = 32'h00000003; expected = 32'h00000007;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SUB: a=0x00000007  b=0x00000007  expected=0x00000000
        test_name = "SUB "; alu_ctrl = 4'b0001; a = 32'h00000007; b = 32'h00000007; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SUB: a=0x00000003  b=0x0000000a  expected=0xfffffff9
        test_name = "SUB "; alu_ctrl = 4'b0001; a = 32'h00000003; b = 32'h0000000A; expected = 32'hFFFFFFF9;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // AND: a=0xf0f0f0f0  b=0x0ff00ff0  expected=0x00f000f0
        test_name = "AND "; alu_ctrl = 4'b0010; a = 32'hF0F0F0F0; b = 32'h0FF00FF0; expected = 32'h00F000F0;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // OR: a=0xf0f0f0f0  b=0x0ff00ff0  expected=0xfff0fff0
        test_name = "OR  "; alu_ctrl = 4'b0011; a = 32'hF0F0F0F0; b = 32'h0FF00FF0; expected = 32'hFFF0FFF0;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // XOR: a=0xffff0000  b=0xff00ff00  expected=0x00ffff00
        test_name = "XOR "; alu_ctrl = 4'b0100; a = 32'hFFFF0000; b = 32'hFF00FF00; expected = 32'h00FFFF00;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // XOR: a=0xa5a5a5a5  b=0xa5a5a5a5  expected=0x00000000
        test_name = "XOR "; alu_ctrl = 4'b0100; a = 32'hA5A5A5A5; b = 32'hA5A5A5A5; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLL: a=0x00000001  b=0x00000004  expected=0x00000010
        test_name = "SLL "; alu_ctrl = 4'b0101; a = 32'h00000001; b = 32'h00000004; expected = 32'h00000010;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLL: a=0x00000001  b=0x00000023  expected=0x00000008
        test_name = "SLL "; alu_ctrl = 4'b0101; a = 32'h00000001; b = 32'h00000023; expected = 32'h00000008;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SRL: a=0x80000000  b=0x00000004  expected=0x08000000
        test_name = "SRL "; alu_ctrl = 4'b0110; a = 32'h80000000; b = 32'h00000004; expected = 32'h08000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SRL: a=0xfffffff0  b=0x00000002  expected=0x3ffffffc
        test_name = "SRL "; alu_ctrl = 4'b0110; a = 32'hFFFFFFF0; b = 32'h00000002; expected = 32'h3FFFFFFC;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SRA: a=0x80000000  b=0x00000004  expected=0xf8000000
        test_name = "SRA "; alu_ctrl = 4'b0111; a = 32'h80000000; b = 32'h00000004; expected = 32'hF8000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SRA: a=0xfffffff0  b=0x00000002  expected=0xfffffffc
        test_name = "SRA "; alu_ctrl = 4'b0111; a = 32'hFFFFFFF0; b = 32'h00000002; expected = 32'hFFFFFFFC;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SRA: a=0x40000000  b=0x00000004  expected=0x04000000
        test_name = "SRA "; alu_ctrl = 4'b0111; a = 32'h40000000; b = 32'h00000004; expected = 32'h04000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SRA: a=0x80000000  b=0x00000024  expected=0xf8000000
        test_name = "SRA "; alu_ctrl = 4'b0111; a = 32'h80000000; b = 32'h00000024; expected = 32'hF8000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLT: a=0xffffffff  b=0x00000001  expected=0x00000001
        test_name = "SLT "; alu_ctrl = 4'b1000; a = 32'hFFFFFFFF; b = 32'h00000001; expected = 32'h00000001;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLT: a=0x00000001  b=0xffffffff  expected=0x00000000
        test_name = "SLT "; alu_ctrl = 4'b1000; a = 32'h00000001; b = 32'hFFFFFFFF; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLT: a=0x00000005  b=0x00000005  expected=0x00000000
        test_name = "SLT "; alu_ctrl = 4'b1000; a = 32'h00000005; b = 32'h00000005; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLTU: a=0xffffffff  b=0x00000001  expected=0x00000000
        test_name = "SLTU"; alu_ctrl = 4'b1001; a = 32'hFFFFFFFF; b = 32'h00000001; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // SLTU: a=0x00000001  b=0xffffffff  expected=0x00000001
        test_name = "SLTU"; alu_ctrl = 4'b1001; a = 32'h00000001; b = 32'hFFFFFFFF; expected = 32'h00000001;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // BAD: a=0x12345678  b=0x0000ffff  expected=0x00000000
        test_name = "BAD "; alu_ctrl = 4'b1010; a = 32'h12345678; b = 32'h0000FFFF; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        // BAD: a=0xffffffff  b=0xffffffff  expected=0x00000000
        test_name = "BAD "; alu_ctrl = 4'b1111; a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; expected = 32'h00000000;
        #10;
        if (result !== expected || zero !== (expected == 32'h0)) begin
            errors = errors + 1;
            $display("FAIL %s ctrl=%b a=%h b=%h result=%h zero=%b (expected %h)", test_name, alu_ctrl, a, b, result, zero, expected);
        end else
            $display("PASS %s ctrl=%b a=%h b=%h result=%h zero=%b", test_name, alu_ctrl, a, b, result, zero);

        if (errors == 0) $display("ALL 24 ALU TESTS PASSED");
        else             $display("%0d ALU TEST(S) FAILED", errors);
        $finish;
    end
endmodule
