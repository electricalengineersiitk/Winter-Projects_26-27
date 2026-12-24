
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

        // I-type positive: ADDI, immediate = 10
        instr = 32'h00A00093;
        #10;

        // I-type negative: ADDI, immediate = -5
        instr = 32'hFFB00093;
        #10;

        // I-type positive: LW, immediate = 20
        instr = 32'h01402083;
        #10;

        // I-type negative: LW, immediate = -8
        instr = 32'hFF802083;
        #10;

        // S-type positive: SW, immediate = 12
        instr = 32'h00B02623;
        #10;

        // S-type negative: SW, immediate = -16
        instr = 32'hFEB02823;
        #10;

        // B-type positive: BEQ, immediate = 16
        instr = 32'h00208863;
        #10;

        // B-type negative: BEQ, immediate = -16
        instr = 32'hFE2088E3;
        #10;

        // Unsupported opcode
        instr = 32'h00000033;
        #10;

        $finish;
    end

endmodule
