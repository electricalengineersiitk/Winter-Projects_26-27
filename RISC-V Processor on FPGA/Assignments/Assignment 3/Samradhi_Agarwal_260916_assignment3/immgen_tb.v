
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

        // I-type: ADDI, +25
        instr = {12'd25, 5'd1, 3'b000,
                 5'd2, 7'b0010011};
        #10;
        $display("I-type +25: imm = %d", $signed(imm));

        // I-type: ADDI, -12
        instr = {12'hFF4, 5'd1, 3'b000,
                 5'd2, 7'b0010011};
        #10;
        $display("I-type -12: imm = %d", $signed(imm));

        // S-type: SW, +20
        instr = {7'd1, 5'd1, 5'd2, 3'b010,
                 5'd20, 7'b0100011};
        #10;
        $display("S-type +20: imm = %d", $signed(imm));

        // S-type: SW, -8
        instr = {7'b1111111, 5'd1, 5'd2, 3'b010,
                 5'b11000, 7'b0100011};
        #10;
        $display("S-type -8: imm = %d", $signed(imm));

        // B-type: BEQ, +16
        instr = {1'b0, 6'b000000, 5'd1, 5'd2,
                 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;
        $display("B-type +16: imm = %d, bit0 = %b",
                 $signed(imm), imm[0]);

        // B-type: BEQ, -16
        instr = {1'b1, 6'b111111, 5'd1, 5'd2,
                 3'b000, 4'b1000, 1'b1, 7'b1100011};
        #10;
        $display("B-type -16: imm = %d, bit0 = %b",
                 $signed(imm), imm[0]);

        // Unsupported opcode
        instr = 32'h0000007F;
        #10;
        $display("Unsupported opcode: imm = %d", imm);

        #10;
        $finish;

    end

endmodule
