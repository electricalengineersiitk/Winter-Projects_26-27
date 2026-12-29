`timescale 1ns/1ps
module immgen_tb;
    reg [31:0] instr;
    wire [31:0] imm;
    integer errors;
    immgen dut (.instr(instr), .imm(imm));
    function [31:0] enc_i(input [11:0] i12, input [4:0] rs1,
                           input [2:0] f3, input [4:0] rd, input [6:0] op);
        enc_i = {i12, rs1, f3, rd, op};
    endfunction
    function [31:0] enc_s(input [11:0] i12, input [4:0] rs2,
                           input [4:0] rs1, input [2:0] f3);
        enc_s = {i12[11:5], rs2, rs1, f3, i12[4:0], 7'b0100011};
    endfunction
    function [31:0] enc_b(input [12:0] i13, input [4:0] rs2,
                           input [4:0] rs1, input [2:0] f3);
        enc_b = {i13[12], i13[10:5], rs2, rs1, f3, i13[4:1], i13[11], 7'b1100011};
    endfunction
    task check(input [255:0] name, input [31:0] ins, input [31:0] expected);
        begin
            instr = ins; #10;
            if (imm !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: instr=%h imm=%h expected=%h", name, instr, imm, expected);
            end else $display("PASS %0s: instr=%h imm=%h", name, instr, imm);
        end
    endtask
    initial begin
        $dumpfile("immgen.vcd"); $dumpvars(0, immgen_tb); errors = 0;
        check("ADDI +5", enc_i(12'd5, 1, 0, 2, 7'b0010011), 5);
        check("ADDI -1", enc_i(12'hFFF, 1, 0, 2, 7'b0010011), 32'hFFFFFFFF);
        check("ADDI +2047", enc_i(12'h7FF, 1, 0, 2, 7'b0010011), 2047);
        check("ADDI -2048", enc_i(12'h800, 1, 0, 2, 7'b0010011), 32'hFFFFF800);
        check("LW +100", enc_i(12'd100, 3, 2, 4, 7'b0000011), 100);
        check("LW -4", enc_i(12'hFFC, 3, 2, 4, 7'b0000011), 32'hFFFFFFFC);
        check("SW +8", enc_s(12'd8, 6, 7, 2), 8);
        check("SW +2047", enc_s(12'h7FF, 6, 7, 2), 2047);
        check("SW -4", enc_s(12'hFFC, 6, 7, 2), 32'hFFFFFFFC);
        check("SW -2048", enc_s(12'h800, 6, 7, 2), 32'hFFFFF800);
        check("BEQ +8", enc_b(13'd8, 2, 1, 0), 8);
        check("BEQ +4094", enc_b(13'h0FFE, 2, 1, 0), 4094);
        check("BEQ -8", enc_b(13'h1FF8, 2, 1, 0), 32'hFFFFFFF8);
        check("BEQ -4096", enc_b(13'h1000, 2, 1, 0), 32'hFFFFF000);
        check("BEQ bit zero", enc_b(13'h0AAA, 2, 1, 0), 2730);
        if (imm[0] !== 1'b0) begin errors = errors + 1; $display("FAIL B bit 0"); end
        else $display("PASS B bit 0");
        check("R ADD", 32'h002081B3, 0);
        check("LUI", 32'h123452B7, 0);
        check("JAL", 32'hFFFFF0EF, 0);
        check("All ones", 32'hFFFFFFFF, 0);
        if (errors == 0) $display("ALL IMMGEN TESTS PASSED");
        else $fatal(1, "IMMGEN TESTS FAILED: %0d", errors);
        $finish;
    end
endmodule
