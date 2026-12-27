`timescale 1ns/1ps

// Self-checking testbench for the 32-bit ALU.
// Every operation is tested, plus the special cases the assignment asks for:
//   * SUB with equal operands -> result 0, zero flag 1
//   * SRA with negative operands (sign bit is copied in)
//   * -1 vs +1 with SLT (signed: -1 < 1 -> 1) and SLTU (unsigned: 0xFFFFFFFF > 1 -> 0)
//   * shift amounts above 31 (only b[4:0] is used)
//   * unsupported control codes -> result 0
//
// "op" is an ASCII label for GTKWave: right-click it -> Data Format -> ASCII.

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    reg  [8*5-1:0] op;       // operation name, shown as ASCII in GTKWave
    integer errors = 0, tests = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [3:0] ctrl, input [8*5-1:0] name,
               input [31:0] in_a, input [31:0] in_b,
               input [31:0] exp_result);
        begin
            alu_ctrl = ctrl; op = name; a = in_a; b = in_b;
            #10;
            tests = tests + 1;
            if (result !== exp_result || zero !== (exp_result == 32'd0)) begin
                errors = errors + 1;
                $display("FAIL %-5s a=%h b=%h -> result=%h zero=%b (expected %h zero=%b)",
                         name, a, b, result, zero, exp_result, exp_result == 32'd0);
            end else
                $display("PASS %-5s a=%h b=%h -> result=%h zero=%b",
                         name, a, b, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        check(4'b0000, "ADD",  32'd15,        32'd27,        32'd42);
        check(4'b0000, "ADD",  32'hFFFF_FFFF, 32'd1,         32'd0);         // -1 + 1 = 0, zero=1
        check(4'b0000, "ADD",  32'hFFFF_FFFB, 32'd3,         32'hFFFF_FFFE); // -5 + 3 = -2

        // SUB
        check(4'b0001, "SUB",  32'd100,       32'd58,        32'd42);
        check(4'b0001, "SUB",  32'd1234,      32'd1234,      32'd0);         // equal operands -> zero=1
        check(4'b0001, "SUB",  32'hDEAD_BEEF, 32'hDEAD_BEEF, 32'd0);         // equal operands -> zero=1
        check(4'b0001, "SUB",  32'd5,         32'd7,         32'hFFFF_FFFE); // 5 - 7 = -2

        // AND / OR / XOR
        check(4'b0010, "AND",  32'hF0F0_F0F0, 32'hFF00_FF00, 32'hF000_F000);
        check(4'b0010, "AND",  32'hAAAA_AAAA, 32'h5555_5555, 32'd0);         // zero=1
        check(4'b0011, "OR",   32'hF0F0_F0F0, 32'h0F0F_0000, 32'hFFFF_F0F0);
        check(4'b0100, "XOR",  32'hFFFF_0000, 32'hFF00_FF00, 32'h00FF_FF00);
        check(4'b0100, "XOR",  32'h1234_5678, 32'h1234_5678, 32'd0);         // x ^ x = 0

        // SLL
        check(4'b0101, "SLL",  32'h0000_0001, 32'd4,         32'h0000_0010);
        check(4'b0101, "SLL",  32'h8000_0001, 32'd1,         32'h0000_0002);
        check(4'b0101, "SLL",  32'h0000_0001, 32'd33,        32'h0000_0002); // 33 -> b[4:0]=1

        // SRL (fills with zeros even for negative numbers)
        check(4'b0110, "SRL",  32'h0000_00F0, 32'd4,         32'h0000_000F);
        check(4'b0110, "SRL",  32'h8000_0000, 32'd4,         32'h0800_0000);
        check(4'b0110, "SRL",  32'hFFFF_FFF0, 32'd36,        32'h0FFF_FFFF); // 36 -> b[4:0]=4

        // SRA (negative operands: copies the sign bit in)
        check(4'b0111, "SRA",  32'h8000_0000, 32'd4,         32'hF800_0000);
        check(4'b0111, "SRA",  32'hFFFF_FFF0, 32'd2,         32'hFFFF_FFFC); // -16 >>> 2 = -4
        check(4'b0111, "SRA",  32'hFFFF_FF00, 32'd31,        32'hFFFF_FFFF); // -256 >>> 31 = -1
        check(4'b0111, "SRA",  32'h7FFF_FFF0, 32'd4,         32'h07FF_FFFF); // positive: fills with 0

        // SLT (signed)
        check(4'b1000, "SLT",  32'hFFFF_FFFF, 32'd1,         32'd1);         // -1 < +1  -> 1
        check(4'b1000, "SLT",  32'd1,         32'hFFFF_FFFF, 32'd0);         // +1 < -1  -> 0
        check(4'b1000, "SLT",  32'd5,         32'd5,         32'd0);

        // SLTU (unsigned)
        check(4'b1001, "SLTU", 32'hFFFF_FFFF, 32'd1,         32'd0);         // 0xFFFFFFFF < 1 -> 0
        check(4'b1001, "SLTU", 32'd1,         32'hFFFF_FFFF, 32'd1);         // 1 < 0xFFFFFFFF -> 1
        check(4'b1001, "SLTU", 32'd3,         32'd9,         32'd1);

        // Unsupported control codes -> 0
        check(4'b1010, "NONE", 32'd15,        32'd27,        32'd0);
        check(4'b1111, "NONE", 32'hFFFF_FFFF, 32'hFFFF_FFFF, 32'd0);

        #10;
        if (errors == 0) $display("ALL %0d TESTS PASSED", tests);
        else             $display("%0d of %0d TESTS FAILED", errors, tests);
        $finish;
    end
endmodule
