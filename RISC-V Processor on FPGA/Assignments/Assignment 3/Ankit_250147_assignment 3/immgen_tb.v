`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    wire signed [31:0] imm_signed = imm;
    wire imm_bit0 = imm[0];

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        $display("Time |   instr    |    imm     | signed(imm) | imm[0]");
        $display("-----+------------+------------+-------------+-------");
        $monitor("%4t | 0x%08h | 0x%08h | %11d |   %b", $time, instr, imm, imm_signed, imm_bit0);

        // I-type ADDI (opcode 7'b0010011): ADDI x5, x1, +10
        instr = {12'sd10, 5'd1, 3'b000, 5'd5, 7'b0010011}; #10;
        // I-type ADDI (opcode 7'b0010011): ADDI x5, x1, -4
        instr = {-12'sd4, 5'd1, 3'b000, 5'd5, 7'b0010011}; #10;

        // I-type LW (opcode 7'b0000011): LW x5, +8(x1)
        instr = {12'sd8, 5'd1, 3'b010, 5'd5, 7'b0000011}; #10;
        // I-type LW (opcode 7'b0000011): LW x5, -16(x1)
        instr = {-12'sd16, 5'd1, 3'b010, 5'd5, 7'b0000011}; #10;

        // S-type SW (opcode 7'b0100011): SW x2, +12(x1) -> imm = 12'h00C
        instr = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'b01100, 7'b0100011}; #10;
        // S-type SW (opcode 7'b0100011): SW x2, -12(x1) -> imm = 12'hFF4 (1111111_10100)
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b10100, 7'b0100011}; #10;

        // B-type BEQ (opcode 7'b1100011): BEQ x1, x2, +16 -> imm[12:0] = 13'b0_0000_0001_0000
        // imm[12]=0, imm[10:5]=000000, imm[4:1]=1000, imm[11]=0
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}; #10;

        // B-type BEQ (opcode 7'b1100011): BEQ x1, x2, -8 -> imm[12:0] = 13'b1_1111_1111_1000
        // imm[12]=1, imm[10:5]=111111, imm[4:1]=1100, imm[11]=1
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10;

        // Other opcode (R-type ADD: 7'b0110011) -> imm = 0
        instr = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}; #10;

        $finish;
    end
endmodule
