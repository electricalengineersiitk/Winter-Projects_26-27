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

        $display("Time |   instr    |    imm (hex)   |  imm (dec)  | Format / Case");
        $display("--------------------------------------------------------------------");

        // I-type (ADDI) positive: +10 (0x00A) -> addi x1, x0, 10
        instr = {12'h00A, 5'd0, 3'b000, 5'd1, 7'b0010011}; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | I-type (ADDI) +10", $time, instr, imm, $signed(imm));

        // I-type (LW) negative: -16 (0xFF0) -> lw x2, -16(x3)
        instr = {12'hFF0, 5'd3, 3'b010, 5'd2, 7'b0000011}; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | I-type (LW) -16", $time, instr, imm, $signed(imm));

        // S-type (SW) positive: +24 (12'b0000000_11000) -> sw x4, 24(x5)
        instr = {7'b0000000, 5'd4, 5'd5, 3'b010, 5'b11000, 7'b0100011}; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | S-type (SW) +24", $time, instr, imm, $signed(imm));

        // S-type (SW) negative: -12 (12'hFF4 = 12'b1111111_10100) -> sw x4, -12(x5)
        instr = {7'b1111111, 5'd4, 5'd5, 3'b010, 5'b10100, 7'b0100011}; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | S-type (SW) -12", $time, instr, imm, $signed(imm));

        // B-type (BEQ) positive: +16 (13'b0_0_000000_1000_0) -> beq x1, x2, +16
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | B-type (BEQ) +16 (bit0=%b)", $time, instr, imm, $signed(imm), imm[0]);

        // B-type (BEQ) negative: -8 (13'b1_1_111111_1100_0) -> beq x1, x2, -8
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | B-type (BEQ) -8  (bit0=%b)", $time, instr, imm, $signed(imm), imm[0]);

        // Unsupported opcode (R-type: 0110011) -> imm should be 0
        instr = 32'h002081B3; #10;
        $display("%4t | 0x%h |   0x%h   | %11d | Other opcode (R-type)", $time, instr, imm, $signed(imm));

        $finish;
    end
endmodule
