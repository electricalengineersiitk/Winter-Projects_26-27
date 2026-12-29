`timescale 1ns/1ps

module immgen_tb;

    reg [31:0] instr;  
    wire [31:0] imm;

    immgen inst (.instr(instr),.imm(imm));

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-TYPE Format: {imm, rs1, funct3, rd, opcode}

        // ADDI x5, x1, 10
        instr = {12'd10, 5'd1, 3'b000, 5'd5, 7'b0010011};
        #10;
        $display("ADDI +10: imm = %0d", $signed(imm));

        // ADDI x5, x1, -4
        instr = {12'b111111111100, 5'd1, 3'b000, 5'd5, 7'b0010011};
        #10;
        $display("ADDI -4: imm = %0d", $signed(imm));


        // I-TYPE: LW has same instruction format as ADDI, different opcode.

        // LW x5, 8(x1)
        instr = {12'd8, 5'd1, 3'b010, 5'd5, 7'b0000011};
        #10;
        $display("LW +8: imm = %0d", $signed(imm));

        // LW x5, -8(x1)
        instr = {12'b111111111000, 5'd1, 3'b010, 5'd5, 7'b0000011};
        #10;
        $display("LW -8: imm = %0d", $signed(imm));


        // ------ S-TYPE Format: {imm[11:5], rs2, rs1, funct3, imm[4:0], opcode}

        // SW x2, 8(x1)
        // +8 = 0000000_01000
        instr = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'b01000, 7'b0100011};
        #10;
        $display("SW +8: imm = %0d", $signed(imm));

        // SW x2, -8(x1)
        // -8 = 1111111_11000
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b11000, 7'b0100011};
        #10;
        $display("SW -8: imm = %0d", $signed(imm));


        //  --- B TYPE format: {imm[12], imm[10:5], rs2, rs1, funct3, imm[4:1], imm[11], opcode}

        // BEQ x1, x2, +16
        instr = {1'b0, 6'b000000, 5'd2, 5'd1,
                 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;
        $display("BEQ +16: imm = %0d, bit0 = %b", $signed(imm), imm[0]);

        // BEQ x1, x2, -8
        instr = {1'b1, 6'b111111, 5'd2, 5'd1,
                 3'b000, 4'b1100, 1'b1, 7'b1100011};
        #10;
        $display("BEQ -8: imm = %0d, bit0 = %b", $signed(imm), imm[0]);


        // UNSUPPORTED opcode- R-type ADD x3, x1, x2
        // Immediate generator should return zero.
        instr = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011};
        #10;
        $display("Unsupported opcode: imm = %0d", imm);

        $finish;
    end

endmodule