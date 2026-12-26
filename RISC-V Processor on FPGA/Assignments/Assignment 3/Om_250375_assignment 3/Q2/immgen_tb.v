`timescale 1ns/1ps
`include "immgen.v"

module immgen_tb();
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0;

    immgen DUT (.instr(instr), .imm(imm));

    task check(input [31:0] ins, input [31:0] expected, input [127:0] name);
        begin
            instr = ins;
            #1;
            if (imm !== expected) begin
                errors = errors + 1;
                $display("%0s FAIL: instr=%h imm=%h expected=%h", name, ins, imm, expected);
            end else
                $display("%0s PASS: instr=%h imm=%h (%0d)", name, ins, imm, $signed(imm));
        end
    endtask

    initial begin
        $dumpfile("immgen_tb.vcd");
        $dumpvars(0, immgen_tb);

        check(32'h00510093, 32'd5,      "ADDI +5");
        check(32'hFFB10093, -32'sd5,    "ADDI -5");
        check(32'h7FF10093, 32'd2047,   "ADDI max");
        check(32'h80010093, -32'sd2048, "ADDI min");

        check(32'h00812083, 32'd8,      "LW +8");
        check(32'hFF812083, -32'sd8,    "LW -8");

        check(32'h00112423, 32'd8,      "SW +8");
        check(32'hFE112C23, -32'sd8,    "SW -8");
        check(32'h7E112FA3, 32'd2047,   "SW max");
        check(32'h80112023, -32'sd2048, "SW min");

        check(32'h00208463, 32'd8,      "BEQ +8");
        check(32'hFE208CE3, -32'sd8,    "BEQ -8");
        check(32'h00208063, 32'd0,      "BEQ 0");
        check(32'h7E208FE3, 32'd4094,   "BEQ max");
        check(32'h80208063, -32'sd4096, "BEQ min");

        instr = 32'hFE208CE3; #1;
        if (imm[0] !== 1'b0) begin errors = errors + 1; $display("BEQ bit0 FAIL"); end
        else $display("BEQ bit0 PASS: imm[0] = 0");

        check(32'hFFFFF033, 32'd0, "R-type");
        check(32'hFFFFF0B7, 32'd0, "LUI");
        check(32'hFFFFFFFF, 32'd0, "all ones");
        check(32'h00000000, 32'd0, "all zeros");

        if (errors == 0) $display("ALL TESTCASES PASSED");
        else             $display("TESTS FAILED: %0d errors", errors);
        $finish;
    end
endmodule
