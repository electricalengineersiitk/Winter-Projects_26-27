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

        instr = {12'd10, 5'd1, 3'b000, 5'd5, 7'b0010011}; #10;

        instr = {12'hFFC, 5'd1, 3'b000, 5'd5, 7'b0010011}; #10;

        instr = {12'd8, 5'd1, 3'b010, 5'd5, 7'b0000011}; #10;

        instr = {12'hFF8, 5'd1, 3'b010, 5'd5, 7'b0000011}; #10;

        instr = {7'b0000000, 5'd2, 5'd1, 3'b010, 5'b01100, 7'b0100011}; #10;

        instr = {7'b1111111, 5'd2, 5'd1, 3'b010, 5'b10100, 7'b0100011}; #10;

        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}; #10;

        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10;

        instr = 32'h0020_81B3; #10;

        $finish;
    end
endmodule
