`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0;
    immgen dut (.instr(instr), .imm(imm));
    function [31:0] enc_i(input [11:0] i, input [4:0] rs1, input [2:0] f3,
                          input [4:0] rd, input [6:0] op);
        enc_i = {i, rs1, f3, rd, op};
    endfunction
    function [31:0] enc_s(input [11:0] i, input [4:0] rs2, input [4:0] rs1);
        enc_s = {i[11:5], rs2, rs1, 3'b010, i[4:0], 7'b0100011};
    endfunction
    function [31:0] enc_b(input [12:0] i, input [4:0] rs2, input [4:0] rs1);
        enc_b = {i[12], i[10:5], rs2, rs1, 3'b000, i[4:1], i[11], 7'b1100011};
    endfunction
    task check(input [31:0] ins, input [31:0] exp, input [8*28-1:0] name);
        begin
            instr = ins; #10;
            if (imm !== exp) begin
                errors = errors + 1;
                $display("FAIL %-28s instr=%h imm=%h exp=%h", name, ins, imm, exp);
            end else
                $display("PASS %-28s instr=%h imm=%h (%0d)", name, ins, imm, $signed(imm));
        end
    endtask
    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        check(enc_i(12'd5,     5'd2, 3'b000, 5'd1, 7'b0010011), 32'd5,          "ADDI +5");
        check(enc_i(12'd2047,  5'd2, 3'b000, 5'd1, 7'b0010011), 32'd2047,       "ADDI +2047 (max)");
        check(enc_i(-12'sd1,   5'd2, 3'b000, 5'd1, 7'b0010011), 32'hFFFFFFFF,   "ADDI -1");
        check(enc_i(-12'sd2048,5'd2, 3'b000, 5'd1, 7'b0010011), 32'hFFFFF800,   "ADDI -2048 (min)");
        check(enc_i(12'd16,    5'd2, 3'b010, 5'd1, 7'b0000011), 32'd16,         "LW +16");
        check(enc_i(-12'sd8,   5'd2, 3'b010, 5'd1, 7'b0000011), 32'hFFFFFFF8,   "LW -8");
        check(enc_s(12'd12,    5'd3, 5'd2), 32'd12,         "SW +12");
        check(enc_s(12'd2047,  5'd3, 5'd2), 32'd2047,       "SW +2047 (max)");
        check(enc_s(-12'sd4,   5'd3, 5'd2), 32'hFFFFFFFC,   "SW -4");
        check(enc_s(-12'sd2048,5'd3, 5'd2), 32'hFFFFF800,   "SW -2048 (min)");
        check(enc_b(13'd8,     5'd2, 5'd1), 32'd8,          "BEQ +8");
        check(enc_b(13'd4094,  5'd2, 5'd1), 32'd4094,       "BEQ +4094 (max)");
        check(enc_b(-13'sd4,   5'd2, 5'd1), 32'hFFFFFFFC,   "BEQ -4");
        check(enc_b(-13'sd4096,5'd2, 5'd1), 32'hFFFFF000,   "BEQ -4096 (min)");
        check(enc_b(13'd2048,  5'd2, 5'd1), 32'd2048,       "BEQ +2048 (bit11 set)");
        instr = {25'h1FFFFFF, 7'b1100011}; #10;
        if (imm[0] !== 1'b0) begin errors = errors + 1; $display("FAIL B-type bit0 not zero"); end
        else $display("PASS B-type bit0 == 0 (imm=%h)", imm);
        check({25'h1FFFFFF, 7'b0110011}, 32'd0, "R-type opcode -> 0");
        check({25'h1FFFFFF, 7'b0110111}, 32'd0, "LUI opcode -> 0");
        check({25'h1FFFFFF, 7'b1101111}, 32'd0, "JAL opcode -> 0");
        check(32'h00000000,              32'd0, "all zeros -> 0");
        if (errors == 0) $display("\nALL IMMGEN TESTS PASSED");
        else             $display("\n%0d IMMGEN TEST(S) FAILED", errors);
        $finish;
    end
endmodule
