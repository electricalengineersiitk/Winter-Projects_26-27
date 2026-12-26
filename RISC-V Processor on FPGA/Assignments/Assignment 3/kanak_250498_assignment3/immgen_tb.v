
`timescale 1ns/1ps

module immgen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    // Instantiate Immediate Generator
    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin

        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type ADDI: +12
        instr = {12'h00C, 5'd2, 3'b000, 5'd1, 7'b0010011};
        #10;
        $display("ADDI +12: imm=%h", imm);

        // I-type ADDI: -12
        instr = {12'hFF4, 5'd2, 3'b000, 5'd1, 7'b0010011};
        #10;
        $display("ADDI -12: imm=%h", imm);

        // I-type LW: +12
        instr = {12'h00C, 5'd2, 3'b010, 5'd1, 7'b0000011};
        #10;
        $display("LW +12: imm=%h", imm);

        // I-type LW: -12
        instr = {12'hFF4, 5'd2, 3'b010, 5'd1, 7'b0000011};
        #10;
        $display("LW -12: imm=%h", imm);

        // S-type SW: +12
        instr = {7'b0000000, 5'd1, 5'd2,
                 3'b010, 5'b01100, 7'b0100011};
        #10;
        $display("SW +12: imm=%h", imm);

        // S-type SW: -12
        instr = {7'b1111111, 5'd1, 5'd2,
                 3'b010, 5'b10100, 7'b0100011};
        #10;
        $display("SW -12: imm=%h", imm);

        // B-type BEQ: +12
        instr = {1'b0, 6'b000000, 5'd2, 5'd1,
                 3'b000, 4'b0110, 1'b0, 7'b1100011};
        #10;
        $display("BEQ +12: imm=%h, bit0=%b", imm, imm[0]);

        // B-type BEQ: -12
        instr = {1'b1, 6'b111111, 5'd2, 5'd1,
                 3'b000, 4'b1010, 1'b1, 7'b1100011};
        #10;
        $display("BEQ -12: imm=%h, bit0=%b", imm, imm[0]);

        // Unsupported opcode
        instr = {25'b0, 7'b1111111};
        #10;
        $display("Invalid opcode: imm=%h", imm);

        $finish;

    end

endmodule
