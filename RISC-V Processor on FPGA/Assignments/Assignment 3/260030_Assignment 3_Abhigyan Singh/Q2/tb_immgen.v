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
        $monitor("t=%0t | instr=%h | imm=%h", $time, instr, imm);

        // I-type: ADDI x3, x1, +14 and ADDI x3, x1, -10
        instr = {12'sd14, 5'd1, 3'b000, 5'd3, 7'b0010011};  #10;
        instr = {-12'sd10, 5'd1, 3'b000, 5'd3, 7'b0010011}; #10;

        // I-type: LW x4, +32(x2) and LW x4, -4(x2)
        instr = {12'sd32, 5'd2, 3'b010, 5'd4, 7'b0000011};  #10;
        instr = {-12'sd4, 5'd2, 3'b010, 5'd4, 7'b0000011};  #10;

        // S-type: SW x5, +12(x2) -> imm = 12'b0000000_01100
        instr = {7'b0000000, 5'd5, 5'd2, 3'b010, 5'b01100, 7'b0100011}; #10;
        // S-type: SW x5, -20(x2) -> imm = -20 (12'b1111110_1100)
        instr = {7'b1111111, 5'd5, 5'd2, 3'b010, 5'b01100, 7'b0100011}; #10;

        // B-type: BEQ x1, x2, +16 -> 13-bit offset 0_0_000000_1000_0
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}; #10;
        // B-type: BEQ x1, x2, -12 -> 13-bit offset 1_1_111111_1010_0
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1010, 1'b1, 7'b1100011}; #10;

        // Other opcode (R-type ADD) -> should return 0
        instr = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}; #10;

        $finish;
    end
endmodule