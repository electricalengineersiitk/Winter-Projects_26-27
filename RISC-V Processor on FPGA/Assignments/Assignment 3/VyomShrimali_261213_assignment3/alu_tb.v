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

        $display("Time | Ctrl |     a      |     b      |   result   | zero | Test");
        $display("------------------------------------------------------------------");

        // ADD
        a = 32'd15; b = 32'd10; alu_ctrl = 4'b0000; #10;
        $display("%4t | %b | %10d | %10d | %10d |  %b   | ADD", $time, alu_ctrl, a, b, result, zero);

        // SUB (normal)
        a = 32'd25; b = 32'd10; alu_ctrl = 4'b0001; #10;
        $display("%4t | %b | %10d | %10d | %10d |  %b   | SUB", $time, alu_ctrl, a, b, result, zero);

        // SUB (equal operands -> zero flag should be 1)
        a = 32'd42; b = 32'd42; alu_ctrl = 4'b0001; #10;
        $display("%4t | %b | %10d | %10d | %10d |  %b   | SUB (equal, zero=1)", $time, alu_ctrl, a, b, result, zero);

        // AND
        a = 32'h00FF_0F0F; b = 32'h0F0F_00FF; alu_ctrl = 4'b0010; #10;
        $display("%4t | %b | 0x%h | 0x%h | 0x%h |  %b   | AND", $time, alu_ctrl, a, b, result, zero);

        // OR
        a = 32'h00FF_0F0F; b = 32'h0F0F_00FF; alu_ctrl = 4'b0011; #10;
        $display("%4t | %b | 0x%h | 0x%h | 0x%h |  %b   | OR", $time, alu_ctrl, a, b, result, zero);

        // XOR
        a = 32'hAAAA_5555; b = 32'hFFFF_0000; alu_ctrl = 4'b0100; #10;
        $display("%4t | %b | 0x%h | 0x%h | 0x%h |  %b   | XOR", $time, alu_ctrl, a, b, result, zero);

        // SLL (using lower 5 bits: b = 36 => 36 & 31 = 4)
        a = 32'h0000_0003; b = 32'd36; alu_ctrl = 4'b0101; #10;
        $display("%4t | %b | 0x%h | %10d | 0x%h |  %b   | SLL (b[4:0]=4)", $time, alu_ctrl, a, b, result, zero);

        // SRL
        a = 32'h8000_0000; b = 32'd4; alu_ctrl = 4'b0110; #10;
        $display("%4t | %b | 0x%h | %10d | 0x%h |  %b   | SRL", $time, alu_ctrl, a, b, result, zero);

        // SRA (negative operand -16 >>> 2 = -4)
        a = -32'd16; b = 32'd2; alu_ctrl = 4'b0111; #10;
        $display("%4t | %b | 0x%h | %10d | 0x%h |  %b   | SRA (negative)", $time, alu_ctrl, a, b, result, zero);

        // SLT: -1 < +1 (signed => 1)
        a = -32'd1; b = 32'd1; alu_ctrl = 4'b1000; #10;
        $display("%4t | %b | %10d | %10d | %10d |  %b   | SLT (-1 < 1)", $time, alu_ctrl, $signed(a), $signed(b), result, zero);

        // SLTU: -1 (0xFFFFFFFF) < +1 (unsigned => 0)
        a = -32'd1; b = 32'd1; alu_ctrl = 4'b1001; #10;
        $display("%4t | %b | 0x%h | 0x%h | %10d |  %b   | SLTU (-1 vs 1)", $time, alu_ctrl, a, b, result, zero);

        // Unsupported control code
        a = 32'd15; b = 32'd20; alu_ctrl = 4'b1111; #10;
        $display("%4t | %b | %10d | %10d | %10d |  %b   | Default (unsupported)", $time, alu_ctrl, a, b, result, zero);

        $finish;
    end
endmodule
