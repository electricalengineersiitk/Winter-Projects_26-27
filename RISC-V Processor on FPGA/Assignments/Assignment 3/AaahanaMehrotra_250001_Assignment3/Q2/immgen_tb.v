`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type ADDI positive (+5) and LW negative (-4)
        instr = 32'h0050_0093; #10;
        instr = 32'hFFC1_2103; #10;

        // S-type SW positive (+8) and negative (-8)
        instr = 32'h0031_2423; #10;
        instr = 32'hFE31_2C23; #10;

        // B-type BEQ positive (+8) and negative (-4)
        instr = 32'h0020_8463; #10;
        instr = 32'hFE20_8EE3; #10;

        // Unsupported opcode (R-type ADD) -> 0
        instr = 32'h0020_81B3; #10;

        $finish;
    end
endmodule