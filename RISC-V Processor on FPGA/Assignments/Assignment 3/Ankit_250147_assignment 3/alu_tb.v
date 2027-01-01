`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        $display("Time | ctrl |     a      |     b      |   result   | zero | Note");
        $display("-----+------+------------+------------+------------+------+----------------------------");
        $monitor("%4t | %b | 0x%08h | 0x%08h | 0x%08h |  %b   |", $time, alu_ctrl, a, b, result, zero);

        // 1. ADD
        a = 32'd15; b = 32'd10; alu_ctrl = 4'b0000; #10;
        // 2. SUB (non-zero)
        a = 32'd15; b = 32'd10; alu_ctrl = 4'b0001; #10;
        // 3. SUB with equal operands (zero flag = 1)
        a = 32'd25; b = 32'd25; alu_ctrl = 4'b0001; #10;
        // 4. AND
        a = 32'hF0F0_0F0F; b = 32'hFF00_FF00; alu_ctrl = 4'b0010; #10;
        // 5. OR
        a = 32'hF0F0_0F0F; b = 32'h00FF_00FF; alu_ctrl = 4'b0011; #10;
        // 6. XOR
        a = 32'hAAAA_5555; b = 32'hFFFF_0000; alu_ctrl = 4'b0100; #10;
        // 7. SLL (using only lower 5 bits of b: 0x00000022 -> b[4:0] = 2)
        a = 32'h0000_0005; b = 32'h0000_0022; alu_ctrl = 4'b0101; #10;
        // 8. SRL (zero-fill)
        a = 32'h8000_0008; b = 32'h0000_0042; alu_ctrl = 4'b0110; #10;
        // 9. SRA with negative operand (sign-fill)
        a = -32'sd16; b = 32'd2; alu_ctrl = 4'b0111; #10;
        // 10. SLT: compare -1 (0xFFFFFFFF) with +1 -> 1
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1000; #10;
        // 11. SLTU: compare -1 (0xFFFFFFFF) with +1 -> 0
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1001; #10;
        // 12. Unsupported control code -> result = 0, zero = 1
        a = 32'd123; b = 32'd456; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule
