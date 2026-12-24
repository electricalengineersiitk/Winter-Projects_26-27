`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0, tests = 0;

    immgen dut (.instr(instr), .imm(imm));

    // Instruction encoders: they place the immediate bits the way the RISC-V spec does,
    // so the expected value comes from the spec and not from the DUT's own logic
    function [31:0] enc_i(input [11:0] i, input [4:0] rs1, input [2:0] f3,
                          input [4:0] rd, input [6:0] op);
        enc_i = {i, rs1, f3, rd, op};
    endfunction
    function [31:0] enc_s(input [11:0] i, input [4:0] rs2, input [4:0] rs1,
                          input [2:0] f3, input [6:0] op);
        enc_s = {i[11:5], rs2, rs1, f3, i[4:0], op};
    endfunction
    function [31:0] enc_b(input [12:0] i, input [4:0] rs2, input [4:0] rs1,
                          input [2:0] f3, input [6:0] op);
        enc_b = {i[12], i[10:5], rs2, rs1, f3, i[4:1], i[11], op};
    endfunction

    task check(input [31:0] ins, input [31:0] exp, input [8*26-1:0] name);
        begin
            instr = ins; #10;
            tests = tests + 1;
            if (imm !== exp) begin
                errors = errors + 1;
                $display("FAIL %0s: instr=%h imm=%h (exp %h)", name, ins, imm, exp);
            end else
                $display("PASS %0s: instr=%h imm=%h (%0d)", name, ins, imm, $signed(imm));
        end
    endtask

    task check_b(input [12:0] off, input [8*26-1:0] name);
        reg [31:0] ins;
        begin
            ins = enc_b(off, 5'd2, 5'd1, 3'b000, 7'b1100011);
            check(ins, {{19{off[12]}}, off}, name);
            if (imm[0] !== 1'b0) begin
                errors = errors + 1;
                $display("FAIL %0s: imm[0] is not zero", name);
            end
        end
    endtask

    initial begin
        $dumpfile("immgen_tb.vcd");
        $dumpvars(0, immgen_tb);

        // I-type: ADDI
        check(enc_i(12'd5,     5'd2, 3'b000, 5'd1, 7'b0010011), 32'd5,        "ADDI +5");
        check(enc_i(12'd2047,  5'd2, 3'b000, 5'd1, 7'b0010011), 32'd2047,     "ADDI +2047 (max)");
        check(enc_i(-12'sd1,   5'd2, 3'b000, 5'd1, 7'b0010011), 32'hFFFFFFFF, "ADDI -1");
        check(enc_i(-12'sd2048,5'd2, 3'b000, 5'd1, 7'b0010011), 32'hFFFFF800, "ADDI -2048 (min)");
        // I-type: LW
        check(enc_i(12'd8,     5'd6, 3'b010, 5'd5, 7'b0000011), 32'd8,        "LW +8");
        check(enc_i(-12'sd4,   5'd6, 3'b010, 5'd5, 7'b0000011), 32'hFFFFFFFC, "LW -4");

        // S-type: SW
        check(enc_s(12'd12,    5'd3, 5'd2, 3'b010, 7'b0100011), 32'd12,       "SW +12");
        check(enc_s(12'd2047,  5'd3, 5'd2, 3'b010, 7'b0100011), 32'd2047,     "SW +2047 (max)");
        check(enc_s(12'd33,    5'd3, 5'd2, 3'b010, 7'b0100011), 32'd33,       "SW +33 (both fields)");
        check(enc_s(-12'sd12,  5'd3, 5'd2, 3'b010, 7'b0100011), 32'hFFFFFFF4, "SW -12");
        check(enc_s(-12'sd2048,5'd3, 5'd2, 3'b010, 7'b0100011), 32'hFFFFF800, "SW -2048 (min)");

        // B-type: BEQ (bit 0 always zero)
        check_b(13'd16,               "BEQ +16");
        check_b(13'd4094,             "BEQ +4094 (max)");
        check_b(13'd2050,             "BEQ +2050 (bit 11 set)");
        check_b(13'd6,                "BEQ +6 (bits 1,2)");
        check_b(-13'sd16,             "BEQ -16");
        check_b(-13'sd4096,           "BEQ -4096 (min)");
        check_b(-13'sd2,              "BEQ -2");
        // Raw instruction with instr[7]=1 : must not leak into imm[0]
        check(32'hFFFFFFE3, 32'hFFFFFFFE, "BEQ all-ones fields");
        if (imm[0] !== 1'b0) begin errors = errors + 1; $display("FAIL: imm[0] != 0"); end

        // Other opcodes -> 0
        check(32'h003100B3, 32'd0, "R-type ADD -> 0");
        check(32'hFFFFF037, 32'd0, "LUI -> 0");
        check(32'hFFFFF06F, 32'd0, "JAL -> 0");
        check(32'h00000000, 32'd0, "all-zero instr -> 0");

        $display("----------------------------------------");
        $display("IMMGEN TB done: %0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
