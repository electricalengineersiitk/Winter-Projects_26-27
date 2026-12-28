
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

        $monitor("Time=%0t | Opcode=%b | Immediate=%0d | Hex=%h",
                 $time, instr[6:0], imm, imm);

        // ADDI: Positive immediate (+10)
        instr = {12'd10, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;

        // ADDI: Negative immediate (-1)
        instr = {12'hFFF, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;

        // LW: Positive immediate (+20)
        instr = {12'd20, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;

        // LW: Negative immediate (-2)
        instr = {12'hFFE, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;

        // SW: Positive immediate (+4)
        instr = {7'b0000000, 5'd3, 5'd2, 3'b000, 5'b00100, 7'b0100011};
        #10;

        // SW: Negative immediate (-2)
        instr = {7'b1111111, 5'd3, 5'd2, 3'b000, 5'b11110, 7'b0100011};
        #10;

        // BEQ: Positive immediate (+4)
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000,
                 4'b0010, 1'b0, 7'b1100011};
        #10;

        // BEQ: Negative immediate (-4)
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000,
                 4'b1110, 1'b1, 7'b1100011};
        #10;

        // Unsupported opcode: Immediate should be zero
        instr = 32'h00000033;
        #10;

        $finish;
    end

endmodule
