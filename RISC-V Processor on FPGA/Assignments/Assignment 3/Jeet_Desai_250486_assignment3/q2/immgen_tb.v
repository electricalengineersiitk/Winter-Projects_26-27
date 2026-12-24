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

        instr = {12'h00A, 5'd1, 3'b000, 5'd5, 7'b0010011}; #10; // I-type ADDI positive imm
        instr = {12'hFFC, 5'd1, 3'b000, 5'd5, 7'b0010011}; #10; // I-type ADDI negative imm
        instr = {12'h008, 5'd1, 3'b010, 5'd5, 7'b0000011}; #10; // I-type LW positive imm
        instr = {12'hFF8, 5'd1, 3'b010, 5'd5, 7'b0000011}; #10; // I-type LW negative imm
        instr = {7'd0, 5'd2, 5'd1, 3'b010, 5'd8, 7'b0100011}; #10; // S-type SW positive imm
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b11100, 7'b0100011}; #10; // S-type SW negative imm
        instr = {1'b0, 6'd0, 5'd2, 5'd1, 3'b000, 4'd8, 1'b0, 7'b1100011}; #10; // B-type BEQ positive imm, bit 0 = 0
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10; // B-type BEQ negative imm, bit 0 = 0
        instr = 32'h00000000; #10; // unsupported opcode returns 0

        $finish;
    end
endmodule