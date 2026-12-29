`timescale 1ns/1ns

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        instr,imm
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type ADDI (opcode 0010011): +12 and -12
        instr = {12'd12,  5'd0, 3'b000, 5'd1, 7'b0010011}; #10;
        instr = {-12'd12, 5'd0, 3'b000, 5'd1, 7'b0010011}; #10;

        // I-type LW (opcode 0000011): +16 and -20
        instr = {12'd16,  5'd2, 3'b010, 5'd3, 7'b0000011}; #10;
        instr = {-12'd20, 5'd2, 3'b010, 5'd3, 7'b0000011}; #10;

        // S-type SW (opcode 0100011): +24 (0000000_11000) and -8 (1111111_11000)
        instr = {7'b0000000, 5'd5, 5'd4, 3'b010, 5'b11000, 7'b0100011}; #10;
        instr = {7'b1111111, 5'd5, 5'd4, 3'b010, 5'b11000, 7'b0100011}; #10;

        // B-type BEQ (opcode 1100011): +36 and -24 (bit 0 = 0)
        // +36 = 0_0_000001_0010_0
        instr = {1'b0, 6'b000001, 5'd7, 5'd6, 3'b000, 4'b0010, 1'b0, 7'b1100011}; #10;
        // -24 = 1_1_111111_0100_0
        instr = {1'b1, 6'b111111, 5'd7, 5'd6, 3'b000, 4'b0100, 1'b1, 7'b1100011}; #10;

        // Unsupported opcode (R-type ADD, opcode 0110011) -> 0
        instr = 32'h002081B3; #10;

        $finish;
    end
endmodule