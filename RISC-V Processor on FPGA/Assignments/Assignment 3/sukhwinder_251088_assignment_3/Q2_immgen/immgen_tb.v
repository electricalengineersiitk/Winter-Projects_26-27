`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0;

    immgen dut (.instr(instr), .imm(imm));

    // Instruction builders
    function [31:0] mk_i(input [6:0] op, input [11:0] i);
        mk_i = {i, 5'd2, 3'b000, 5'd1, op};
    endfunction
    function [31:0] mk_s(input [11:0] i);
        mk_s = {i[11:5], 5'd3, 5'd2, 3'b010, i[4:0], 7'b0100011};
    endfunction
    function [31:0] mk_b(input [12:0] i); // i[0] ignored (always 0)
        mk_b = {i[12], i[10:5], 5'd2, 5'd1, 3'b000, i[4:1], i[11], 7'b1100011};
    endfunction

    task check(input [31:0] ins, input [31:0] exp, input [255:0] name);
        begin
            instr = ins; #10;
            if (imm !== exp) begin
                $display("FAIL %-16s instr=%h imm=%h (exp %h)", name, ins, imm, exp);
                errors = errors + 1;
            end else
                $display("PASS %-16s instr=%h imm=%h (%0d)", name, ins, imm, $signed(imm));
            if (ins[6:0] == 7'b1100011 && imm[0] !== 1'b0) begin
                $display("FAIL %-16s B-type bit0 not zero", name);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type: ADDI
        check(mk_i(7'b0010011, 12'd100),    32'd100,        "ADDI +100");
        check(mk_i(7'b0010011, -12'sd100),  -32'sd100,      "ADDI -100");
        check(mk_i(7'b0010011, 12'h7FF),    32'd2047,       "ADDI max +2047");
        check(mk_i(7'b0010011, 12'h800),    -32'sd2048,     "ADDI min -2048");
        // I-type: LW
        check(mk_i(7'b0000011, 12'd8),      32'd8,          "LW +8");
        check(mk_i(7'b0000011, -12'sd4),    -32'sd4,        "LW -4");
        // S-type: SW
        check(mk_s(12'd20),                 32'd20,         "SW +20");
        check(mk_s(12'h7FF),                32'd2047,       "SW max +2047");
        check(mk_s(-12'sd12),               -32'sd12,       "SW -12");
        check(mk_s(12'h800),                -32'sd2048,     "SW min -2048");
        // B-type: BEQ
        check(mk_b(13'd16),                 32'd16,         "BEQ +16");
        check(mk_b(13'd4094),               32'd4094,       "BEQ max +4094");
        check(mk_b(-13'sd8),                -32'sd8,        "BEQ -8");
        check(mk_b(-13'sd4096),             -32'sd4096,     "BEQ min -4096");
        check(mk_b(13'd2050),               32'd2050,       "BEQ +2050 (bit11)");
        // Other opcodes -> 0
        check(32'hFFFFF033,                 32'd0,          "R-type -> 0");
        check(32'hFFFFF037,                 32'd0,          "LUI -> 0");
        check(32'hFFFFF06F,                 32'd0,          "JAL -> 0");

        if (errors == 0) $display("ALL IMMGEN TESTS PASSED");
        else             $display("%0d IMMGEN TEST(S) FAILED", errors);
        $finish;
    end
endmodule
