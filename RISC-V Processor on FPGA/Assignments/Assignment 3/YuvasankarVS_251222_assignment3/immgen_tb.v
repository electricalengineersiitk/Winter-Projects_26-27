`timescale 1ns / 1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    wire signed [31:0] imm_signed = imm ; 

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        
        $display("Time\tFormat\t\tInstr\t\tImm (hex)\tImm (dec)\tBit0") ;
        $monitor("%0t\t%s\t%h\t%h\t%0d\t\t%b", $time, fmt, instr, imm,imm_signed, imm[0]);

        // I-type (ADDI): positive immediate (+10 = 0x00A)
        fmt = "I-pos"; instr = {12'd10, 5'd1, 3'b000, 5'd2, 7'b0010011}; #10;

        // I-type (LW): negative immediate (-12 = 0xFF4)
        fmt = "I-neg"; instr = {-12'd12, 5'd1, 3'b010, 5'd2, 7'b0000011}; #10;

        // S-type (SW): positive immediate (+16 = 12'b0000000_10000)
        fmt = "S-pos"; instr = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'b10000, 7'b0100011}; #10;

        // S-type (SW): negative immediate (-16 = 12'b1111111_10000)
        fmt = "S-neg"; instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b10000, 7'b0100011}; #10;

        // B-type (BEQ): positive immediate (+12 = 13'b0_0_000000_0110_0)
        fmt = "B-pos"; instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b0110, 1'b0, 7'b1100011}; #10;

        // B-type (BEQ): negative immediate (-8 = 13'b1_1_111111_1100_0)
        fmt = "B-neg"; instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10;

        // Unsupported opcode (R-type: 0110011) -> should return 0
        fmt = "Other"; instr = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}; #10;

        $finish;
    end

    reg [39:0] fmt;
endmodule