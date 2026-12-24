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

        // I-type (ADDI): +10  (imm[11:0] = 12'd10)
        instr = {12'd10, 5'd1, 3'b000, 5'd2, 7'b0010011}; #10;

        // I-type (LW): -16    (imm[11:0] = -12'sd16 = 12'hFF0)
        instr = {-12'sd16, 5'd1, 3'b010, 5'd2, 7'b0000011}; #10;

        // S-type (SW): +20    (imm = 12'd20 -> [11:5]=0000000, [4:0]=10100)
        instr = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'b10100, 7'b0100011}; #10;

        // S-type (SW): -8     (imm = 12'hFF8 -> [11:5]=1111111, [4:0]=11000)
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b11000, 7'b0100011}; #10;

        // B-type (BEQ): +16   (imm[12:0] = 13'b0_0_000000_1000_0)
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}; #10;

        // B-type (BEQ): -8    (imm[12:0] = 13'b1_1_111111_1100_0)
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10;

        // Unsupported opcode (e.g., R-type ADD: 7'b0110011) -> imm = 0
        instr = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}; #10;

        $finish;
    end
endmodule