// Assignment 3 - Q2: Immediate generator testbench (self-checking)
// Suchir Ravva, 251084
`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    integer tests = 0;
    integer fails = 0;

    immgen dut (.instr(instr), .imm(imm));

    // ---- instruction encoders (register fields are filled with dummy values) ----
    function [31:0] enc_i(input [11:0] im, input [6:0] op);
        enc_i = {im, 5'd2, 3'b000, 5'd1, op};
    endfunction
    function [31:0] enc_s(input [11:0] im, input [6:0] op);
        enc_s = {im[11:5], 5'd3, 5'd2, 3'b010, im[4:0], op};
    endfunction
    function [31:0] enc_b(input [12:0] im, input [6:0] op); // im is a byte offset, im[0] = 0
        enc_b = {im[12], im[10:5], 5'd3, 5'd2, 3'b000, im[4:1], im[11], op};
    endfunction

    task check(input [8*40:1] name, input [31:0] ins, input [31:0] exp_imm, input is_branch);
        begin
            instr = ins;
            #10;
            tests = tests + 1;
            if (imm === exp_imm && (!is_branch || imm[0] === 1'b0)) begin
                $display("PASS: %-40s instr=%h opcode=%b -> imm=%h (%0d)%s",
                         name, instr, instr[6:0], imm, $signed(imm),
                         is_branch ? (imm[0] === 1'b0 ? "  imm[0]=0 OK" : "") : "");
            end else begin
                fails = fails + 1;
                $display("FAIL: %-40s instr=%h opcode=%b -> imm=%h (%0d), expected %h (%0d)",
                         name, instr, instr[6:0], imm, $signed(imm), exp_imm, $signed(exp_imm));
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        check("I-type ADDI imm = +25",  enc_i(12'd25,   7'b0010011),  32'd25,           1'b0);
        check("I-type ADDI imm = -12",  enc_i(-12'sd12, 7'b0010011), -32'sd12,          1'b0);
        check("I-type LW   imm = +16",  enc_i(12'd16,   7'b0000011),  32'd16,           1'b0);
        check("I-type LW   imm = -4",   enc_i(-12'sd4,  7'b0000011), -32'sd4,           1'b0);
        check("S-type SW   imm = +36",  enc_s(12'd36,   7'b0100011),  32'd36,           1'b0);
        check("S-type SW   imm = -8",   enc_s(-12'sd8,  7'b0100011), -32'sd8,           1'b0);
        check("B-type BEQ  imm = +24",  enc_b(13'd24,   7'b1100011),  32'd24,           1'b1);
        check("B-type BEQ  imm = -16",  enc_b(-13'sd16, 7'b1100011), -32'sd16,          1'b1);
        check("R-type ADD  opcode -> 0", 32'hFFFF_FFFF & ~32'h7F | 7'b0110011, 32'd0,   1'b0);
        check("U-type LUI  opcode -> 0", 32'h1234_5000 | 7'b0110111,           32'd0,   1'b0);

        #10;
        $display("--------------------------------------------------------------");
        $display("ImmGen testbench: %0d tests, %0d passed, %0d failed", tests, tests - fails, fails);
        if (fails == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
