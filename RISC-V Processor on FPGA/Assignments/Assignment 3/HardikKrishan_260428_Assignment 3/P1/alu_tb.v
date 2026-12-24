`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu uut (
        .a        (a),
        .b        (b),
        .alu_ctrl (alu_ctrl),
        .result   (result),
        .zero     (zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        $monitor("t=%0t | ctrl=%b | a=%h b=%h | result=%h | zero=%b",
                 $time, alu_ctrl, a, b, result, zero);

        // ADD: 10 + 5 = 15 (0x0000000F)
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000; #10;

        // SUB: 10 - 5 = 5 (0x00000005), zero = 0
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001; #10;

        // SUB (zero flag check): 10 - 10 = 0, zero = 1
        a = 32'd10; b = 32'd10; alu_ctrl = 4'b0001; #10;

        // AND, OR, XOR
        a = 32'hF0F0_00FF; b = 32'h0FF0_0F0F;
        alu_ctrl = 4'b0010; #10; // AND -> 00F0_000F
        alu_ctrl = 4'b0011; #10; // OR  -> FFF0_0FFF
        alu_ctrl = 4'b0100; #10; // XOR -> FF00_0FF0

        // SLL: 1 << 4 = 16 (0x00000010)
        a = 32'h0000_0001; b = 32'd4; alu_ctrl = 4'b0101; #10;

        // SRL vs SRA on a negative number (-16 = 0xFFFFFFF0 >> 2)
        a = 32'hFFFF_FFF0; b = 32'd2;
        alu_ctrl = 4'b0110; #10; // SRL -> 3FFF_FFFC (fills with 0s)
        alu_ctrl = 4'b0111; #10; // SRA -> FFFF_FFFC (fills with 1s)

        // SLT vs SLTU on -1 (0xFFFFFFFF) vs +1
        a = 32'hFFFF_FFFF; b = 32'd1;
        alu_ctrl = 4'b1000; #10; // SLT  -> 1 (-1 < +1)
        alu_ctrl = 4'b1001; #10; // SLTU -> 0 (max_uint > 1)

        $finish;
    end
endmodule
