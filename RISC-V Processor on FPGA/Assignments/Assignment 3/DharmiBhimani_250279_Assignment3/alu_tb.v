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

        // 1. ADD: 10 + 5 = 15
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000; #10;

        // 2. SUB: 10 - 5 = 5
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001; #10;

        // 3. SUB equal operands: 25 - 25 = 0, zero = 1
        a = 32'd25; b = 32'd25; alu_ctrl = 4'b0001; #10;

        // 4. AND
        a = 32'hF0F0_0F0F; b = 32'h0FF0_00FF; alu_ctrl = 4'b0010; #10;

        // 5. OR
        a = 32'hF0F0_0F0F; b = 32'h0FF0_00FF; alu_ctrl = 4'b0011; #10;

        // 6. XOR
        a = 32'hF0F0_0F0F; b = 32'h0FF0_00FF; alu_ctrl = 4'b0100; #10;

        // 7. SLL (uses lower 5 bits: 34 & 31 = 2)
        a = 32'h0000_0001; b = 32'd34; alu_ctrl = 4'b0101; #10;

        // 8. SRL: logical right shift of negative number fills with 0s
        a = 32'h8000_0000; b = 32'd4; alu_ctrl = 4'b0110; #10;

        // 9. SRA: arithmetic right shift of negative number fills with 1s
        a = 32'h8000_0000; b = 32'd4; alu_ctrl = 4'b0111; #10;

        // 10. SLT: -1 < +1 -> 1 (signed)
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1000; #10;

        // 11. SLTU: 0xFFFFFFFF < 1 -> 0 (unsigned)
        a = -32'sd1; b = 32'sd1; alu_ctrl = 4'b1001; #10;

        // 12. Unsupported control code -> result = 0, zero = 1
        a = 32'd12; b = 32'd34; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule