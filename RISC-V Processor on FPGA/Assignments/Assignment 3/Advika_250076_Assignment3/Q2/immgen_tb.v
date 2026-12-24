`timescale 1ns/1ps

module immgen_tb;

    reg  [31:0] instr;
    wire [31:0] imm;

    // helper fields
    reg  [11:0] imm12;   // raw 12-bit immediate for I/S types
    reg  [12:0] imm13;   // raw 13-bit immediate for B type (bit0 forced 0)
    reg  [31:0] expected;
    reg  [4:0]  rd, rs1, rs2;
    reg  [2:0]  funct3;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    task check;
        begin
            #1;
            if (imm === expected)
                $display("PASS: instr=%h -> imm=%h (expected %h)", instr, imm, expected);
            else
                $display("FAIL: instr=%h -> imm=%h (expected %h)", instr, imm, expected);
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        rd = 5'd5; rs1 = 5'd1; rs2 = 5'd2; funct3 = 3'b000;

        // ---------- I-type: ADDI, positive immediate (+10) ----------
        imm12 = 12'sd10;
        instr = {imm12, rs1, funct3, rd, 7'b0010011};
        expected = {{20{imm12[11]}}, imm12};
        check;

        // ---------- I-type: ADDI, negative immediate (-4) ----------
        imm12 = -12'sd4;
        instr = {imm12, rs1, funct3, rd, 7'b0010011};
        expected = {{20{imm12[11]}}, imm12};
        check;

        // ---------- I-type: LW, negative offset (-8) ----------
        imm12 = -12'sd8;
        instr = {imm12, rs1, 3'b010, rd, 7'b0000011};
        expected = {{20{imm12[11]}}, imm12};
        check;

        // ---------- S-type: SW, positive offset (+8) ----------
        imm12 = 12'sd8;
        instr = {imm12[11:5], rs2, rs1, 3'b010, imm12[4:0], 7'b0100011};
        expected = {{20{imm12[11]}}, imm12};
        check;

        // ---------- S-type: SW, negative offset (-8) ----------
        imm12 = -12'sd8;
        instr = {imm12[11:5], rs2, rs1, 3'b010, imm12[4:0], 7'b0100011};
        expected = {{20{imm12[11]}}, imm12};
        check;

        // ---------- B-type: BEQ, positive offset (+8), bit0 must be 0 ----------
        imm13 = 13'sd8;
        instr = {imm13[12], imm13[10:5], rs2, rs1, 3'b000, imm13[4:1], imm13[11], 7'b1100011};
        expected = {{19{imm13[12]}}, imm13};
        check;
        if (imm[0] !== 1'b0)
            $display("FAIL: B-type imm bit 0 is not zero (imm=%b)", imm);
        else
            $display("PASS: B-type imm bit 0 is zero, as required");

        // ---------- B-type: BEQ, negative offset (-8) ----------
        imm13 = -13'sd8;
        instr = {imm13[12], imm13[10:5], rs2, rs1, 3'b000, imm13[4:1], imm13[11], 7'b1100011};
        expected = {{19{imm13[12]}}, imm13};
        check;

        // ---------- Unsupported opcode -> imm must be 0 ----------
        instr = {25'b0, 7'b0110011}; // R-type opcode, not handled
        expected = 32'b0;
        check;

        $finish;
    end

endmodule
