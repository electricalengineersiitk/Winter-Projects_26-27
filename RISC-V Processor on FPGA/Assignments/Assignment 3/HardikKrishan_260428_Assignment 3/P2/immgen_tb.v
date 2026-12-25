`timescale 1ns/1ps

module immgen_tb;
    reg         [31:0] instr;
    wire signed [31:0] imm;

    immgen uut (
        .instr (instr),
        .imm   (imm)
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        $monitor("t=%0t | instr=%h | imm=%h (%0d)",
                 $time, instr, imm, imm);

        // I-type (ADDI x1, x0, 5)   -> +5  (0x00000005)
        instr = 32'h0050_0093; #10;

        // I-type (ADDI x1, x0, -4)  -> -4  (0xFFFFFFFC)
        instr = 32'hFFC0_0093; #10;

        // I-type (LW x2, 16(x1))    -> +16 (0x00000010)
        instr = 32'h0100_A103; #10;

        // S-type (SW x2, 8(x1))     -> +8  (0x00000008)
        instr = 32'h0020_A423; #10;

        // S-type (SW x2, -4(x1))    -> -4  (0xFFFFFFFC)
        instr = 32'hFE20_AE23; #10;

        // B-type (BEQ x1, x2, 16)   -> +16 (0x00000010)
        instr = 32'h0020_8863; #10;

        // B-type (BEQ x1, x2, -8)   -> -8  (0xFFFFFFF8)
        instr = 32'hFE20_8CE3; #10;

        // R-type / default (ADD x3, x1, x2) -> 0 (0x00000000)
        instr = 32'h0020_81B3; #10;

        $finish;
    end
endmodule
