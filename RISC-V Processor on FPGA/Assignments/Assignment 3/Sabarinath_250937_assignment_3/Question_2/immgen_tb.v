`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0;

    immgen dut (.instr(instr), .imm(imm));

    function [31:0] enc_i(input [6:0] op, input [11:0] i, input [4:0] rd, rs1, input [2:0] f3);
        enc_i = {i, rs1, f3, rd, op};
    endfunction
    function [31:0] enc_s(input [11:0] i, input [4:0] rs1, rs2);
        enc_s = {i[11:5], rs2, rs1, 3'b010, i[4:0], 7'b0100011};
    endfunction
    function [31:0] enc_b(input [12:0] i, input [4:0] rs1, rs2);
        enc_b = {i[12], i[10:5], rs2, rs1, 3'b000, i[4:1], i[11], 7'b1100011};
    endfunction

    task check(input [31:0] ins, input [31:0] exp);
        begin
            instr = ins; #10;
            if (imm !== exp) begin
                errors = errors + 1;
                $display("FAIL instr=%h imm=%h exp=%h", ins, imm, exp);
            end else
                $display("PASS instr=%h imm=%h (%0d)", ins, imm, $signed(imm));
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        // I-type: ADDI
        check(enc_i(7'b0010011, 12'd100,    5'd1, 5'd2, 3'b000), 32'd100);
        check(enc_i(7'b0010011, -12'sd100,  5'd1, 5'd2, 3'b000), -32'sd100);
        // I-type: LW
        check(enc_i(7'b0000011, 12'd2047,   5'd3, 5'd4, 3'b010), 32'd2047);
        check(enc_i(7'b0000011, -12'sd2048, 5'd3, 5'd4, 3'b010), -32'sd2048);
        // S-type: SW
        check(enc_s(12'd36,     5'd5, 5'd6), 32'd36);
        check(enc_s(-12'sd36,   5'd5, 5'd6), -32'sd36);
        check(enc_s(12'd2047,   5'd5, 5'd6), 32'd2047);
        check(enc_s(-12'sd2048, 5'd5, 5'd6), -32'sd2048);
        // B-type: BEQ
        check(enc_b(13'd16,      5'd7, 5'd8), 32'd16);
        check(enc_b(-13'sd16,    5'd7, 5'd8), -32'sd16);
        check(enc_b(13'd4094,    5'd7, 5'd8), 32'd4094);
        check(enc_b(-13'sd4096,  5'd7, 5'd8), -32'sd4096);
        check(enc_b(13'd2050,    5'd7, 5'd8), 32'd2050);
        // B-type bit 0 must be zero
        instr = 32'hFFFFFFE3; #10;
        if (imm[0] !== 1'b0) begin errors = errors + 1; $display("FAIL B-type bit0 != 0"); end
        else $display("PASS B-type bit0 is zero");
        // other opcodes -> 0
        check(32'hFFFFFF33, 32'd0);   // R-type
        check(32'hFFFFFFB7, 32'd0);   // LUI
        check(32'h00000000, 32'd0);
        if (errors == 0) $display("ALL IMMGEN TESTS PASSED");
        else             $display("%0d IMMGEN TESTS FAILED", errors);
        $finish;
    end
endmodule