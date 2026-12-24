module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire zero;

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

        // 1. ADD: 5 + 3 = 8
        a = 32'b0101; b = 32'b0011; alu_ctrl = 4'b0000; #10;

        // 2. SUB: 5 - 3 = 2
        a = 32'b0101; b = 32'b0011; alu_ctrl = 4'b0001; #10;

        // 3. SUB (equal operands): 4 - 4 = 0, zero = 1
        a = 32'b0100; b = 32'b0100; alu_ctrl = 4'b0001; #10;

        // 4. AND, OR, XOR
        a = 32'b1100; b = 32'b1010; alu_ctrl = 4'b0010; #10; // AND = 1000 (8)
        a = 32'b1100; b = 32'b1010; alu_ctrl = 4'b0011; #10; // OR  = 1110 (14)
        a = 32'b1100; b = 32'b1010; alu_ctrl = 4'b0100; #10; // XOR = 0110 (6)

        // 5. SLL: 1 << 2 = 4
        a = 32'b0001; b = 32'b0010; alu_ctrl = 4'b0101; #10;

        // 6. SRL: 8 >> 1 = 4
        a = 32'b1000; b = 32'b0001; alu_ctrl = 4'b0110; #10;

        // 7. SRA (negative operand): -8 >>> 1 = -4
        a = 32'b1111_1111_1111_1111_1111_1111_1111_1000; b = 32'b0001; alu_ctrl = 4'b0111; #10;

        // 8. SLT: -1 < +1 (signed -> 1)
        a = 32'b1111_1111_1111_1111_1111_1111_1111_1111; b = 32'b0001; alu_ctrl = 4'b1000; #10;

        // 9. SLTU: -1 < +1 (unsigned -> 0)
        a = 32'b1111_1111_1111_1111_1111_1111_1111_1111; b = 32'b0001; alu_ctrl = 4'b1001; #10;

        // 10. Unsupported control code: result = 0, zero = 1
        a = 32'b0101; b = 32'b0011; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule