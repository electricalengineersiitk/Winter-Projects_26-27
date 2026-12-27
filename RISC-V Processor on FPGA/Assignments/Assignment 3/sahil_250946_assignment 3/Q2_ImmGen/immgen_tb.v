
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

        // I-type ADDI: positive immediate +100
        instr = {12'd100, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;

        // I-type ADDI: negative immediate -10
        instr = {12'hFF6, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;

        // I-type LW: positive immediate +20
        instr = {12'd20, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;

        // I-type LW: negative immediate -20
        instr = {12'hFEC, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;

        // S-type SW: positive immediate +100
        instr = {7'b0000011, 5'd2, 5'd1, 3'b010, 5'b00100, 7'b0100011};
        #10;

        // S-type SW: negative immediate -10
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b10110, 7'b0100011};
        #10;

        // B-type BEQ: positive immediate +16
        instr = {1'b0, 6'b000000, 5'b01000, 5'd1, 5'd2, 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;

        // B-type BEQ: negative immediate -16
        instr = {1'b1, 6'b111111, 5'b11000, 5'd1, 5'd2, 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;

        // Unsupported opcode
        instr = 32'h00000000;
        #10;

        $finish;

    end

    initial begin
        $monitor("Time=%0t | INSTR=%h | OPCODE=%b | IMM=%h",
                 $time, instr, instr[6:0], imm);
    end

endmodule
