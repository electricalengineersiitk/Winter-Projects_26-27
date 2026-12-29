`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    integer errors;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    task check_alu;
        input [31:0]      in_a;
        input [31:0]      in_b;
        input [3:0]       in_ctrl;
        input [31:0]      exp_res;
        input             exp_zero;
        input [8*28-1:0]  label;
        begin
            a        = in_a;
            b        = in_b;
            alu_ctrl = in_ctrl;
            #10;
            if (result !== exp_res || zero !== exp_zero) begin
                $display("[FAIL] %0s | ctrl=%b a=0x%08h b=0x%08h | got res=0x%08h z=%b | exp res=0x%08h z=%b",
                         label, alu_ctrl, a, b, result, zero, exp_res, exp_zero);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | ctrl=%b a=0x%08h b=0x%08h | res=0x%08h z=%b",
                         label, alu_ctrl, a, b, result, zero);
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        errors = 0;

        // 1. ADD (basic + wraparound to zero)
        check_alu(32'h0000_000A, 32'h0000_0014, 4'b0000, 32'h0000_001E, 1'b0, "ADD: 10 + 20");
        check_alu(32'hFFFF_FFFF, 32'h0000_0001, 4'b0000, 32'h0000_0000, 1'b1, "ADD: -1 + 1 (zero)");

        // 2. SUB (non-zero + equal operands testing zero flag)
        check_alu(32'h0000_0014, 32'h0000_0005, 4'b0001, 32'h0000_000F, 1'b0, "SUB: 20 - 5");
        check_alu(32'h1234_5678, 32'h1234_5678, 4'b0001, 32'h0000_0000, 1'b1, "SUB: equal operands");

        // 3. Bitwise AND, OR, XOR
        check_alu(32'hF0F0_0F0F, 32'h0FF0_FF00, 4'b0010, 32'h00F0_0F00, 1'b0, "AND");
        check_alu(32'hF0F0_0F0F, 32'h0FF0_FF00, 4'b0011, 32'hFFF0_FF0F, 1'b0, "OR");
        check_alu(32'hF0F0_0F0F, 32'h0FF0_FF00, 4'b0100, 32'hFF00_F00F, 1'b0, "XOR");

        // 4. Shifts (with upper bits set in b to verify b[4:0] masking)
        check_alu(32'h0000_0001, 32'h0000_0025, 4'b0101, 32'h0000_0020, 1'b0, "SLL: b=0x25 (shamt=5)");
        check_alu(32'h8000_0000, 32'h0000_0024, 4'b0110, 32'h0800_0000, 1'b0, "SRL: b=0x24 (shamt=4)");
        check_alu(32'h8000_0000, 32'h0000_0024, 4'b0111, 32'hF800_0000, 1'b0, "SRA: neg, shamt=4");
        check_alu(32'h8000_0000, 32'h0000_001F, 4'b0111, 32'hFFFF_FFFF, 1'b0, "SRA: neg, shamt=31");
        check_alu(32'h4000_0000, 32'h0000_0004, 4'b0111, 32'h0400_0000, 1'b0, "SRA: pos, shamt=4");

        // 5. SLT (signed) and SLTU (unsigned): -1 vs +1 and +1 vs -1
        check_alu(32'hFFFF_FFFF, 32'h0000_0001, 4'b1000, 32'h0000_0001, 1'b0, "SLT: -1 < +1 (true)");
        check_alu(32'h0000_0001, 32'hFFFF_FFFF, 4'b1000, 32'h0000_0000, 1'b1, "SLT: +1 < -1 (false)");
        check_alu(32'hFFFF_FFFF, 32'h0000_0001, 4'b1001, 32'h0000_0000, 1'b1, "SLTU: 0xFFFFFFFF < 1");
        check_alu(32'h0000_0001, 32'hFFFF_FFFF, 4'b1001, 32'h0000_0001, 1'b0, "SLTU: 1 < 0xFFFFFFFF");

        // 6. Unsupported control codes -> result = 0, zero = 1
        check_alu(32'hAAAA_AAAA, 32'h5555_5555, 4'b1010, 32'h0000_0000, 1'b1, "Unsupported ctrl=1010");
        check_alu(32'hAAAA_AAAA, 32'h5555_5555, 4'b1111, 32'h0000_0000, 1'b1, "Unsupported ctrl=1111");

        if (errors == 0)
            $display("\nALL ALU TESTS PASSED (0 errors).");
        else
            $display("\nALU TESTBENCH FAILED with %0d error(s).", errors);

        $finish;
    end
endmodule
