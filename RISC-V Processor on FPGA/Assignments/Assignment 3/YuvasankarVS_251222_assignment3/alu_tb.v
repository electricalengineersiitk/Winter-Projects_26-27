`timescale 1ns / 1ps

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

        $display("Time\tCtrl\tA\t\tB\t\tResult\t\tZero");
        $monitor("%0t\t%b\t%h\t%h\t%h\t%b", $time, alu_ctrl, a, b, result, zero);

        // 1. ADD: 10 + 5 = 15
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000; #10;

        // 2. SUB: 10 - 5 = 5
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001; #10;

        // 3. SUB with equal operands (checks zero flag = 1)
        a = 32'd25; b = 32'd25; alu_ctrl = 4'b0001; #10;

        // 4. AND
        a = 32'hF0F0_0F0F; b = 32'h0FF0_00FF; alu_ctrl = 4'b0010; #10;

        // 5. OR
        a = 32'hF0F0_0F0F; b = 32'h0FF0_00FF; alu_ctrl = 4'b0011; #10;

        // 6. XOR
        a = 32'hF0F0_0F0F; b = 32'h0FF0_00FF; alu_ctrl = 4'b0100; #10;

        // 7. SLL (shift by 4, upper bits ignored)
        a = 32'h0000_0001; b = 32'h0000_0024; alu_ctrl = 4'b0101; #10; // b[4:0] = 4

        // 8. SRL (logical right shift)
        a = 32'hF000_0000; b = 32'd4; alu_ctrl = 4'b0110; #10;

        // 9. SRA with negative operand (arithmetic sign-extending right shift)
        a = 32'hF000_0000; b = 32'd4; alu_ctrl = 4'b0111; #10;

        // 10. SLT: compare -1 with +1 (signed: -1 < 1 -> 1)
        a = -32'd1; b = 32'd1; alu_ctrl = 4'b1000; #10;

        // 11. SLTU: compare -1 with +1 (unsigned: 0xFFFFFFFF < 1 -> 0)
        a = -32'd1; b = 32'd1; alu_ctrl = 4'b1001; #10;

        // 12. Unsupported control code (result should be 0, zero flag = 1)
        a = 32'd10; b = 32'd20; alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule