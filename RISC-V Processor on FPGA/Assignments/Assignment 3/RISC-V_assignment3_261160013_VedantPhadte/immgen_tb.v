`timescale 1ns/1ps

module immgen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin

        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type positive: ADDI +10
        instr = 32'h00A00093;
        #10;

        // I-type negative: ADDI -10
        instr = 32'hFF600093;
        #10;

        // I-type positive: LW +20
        instr = 32'h01402083;
        #10;

        // I-type negative: LW -20
        instr = 32'hFEC02083;
        #10;

        // S-type positive: SW +12
        instr = 32'h00B02623;
        #10;

        // S-type negative: SW -12
        instr = 32'hFEB02A23;
        #10;

        // B-type positive: BEQ +16
        instr = 32'h00008863;
        #10;

        // B-type negative: BEQ -16
        instr = 32'hFE0008E3;
        #10;

        // Unsupported opcode
        instr = 32'h00000033;
        #10;

        $finish;

    end

endmodule