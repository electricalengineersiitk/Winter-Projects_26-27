`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0;

    immgen dut (.instr(instr), .imm(imm));

    task check(input [31:0] i, input [31:0] expected, input [255:0] name);
        begin
            instr = i; #1;
            if (imm !== expected) begin
                $display("FAIL %0s: instr=%h imm=%h expected=%h", name, i, imm, expected);
                errors = errors + 1;
            end else
                $display("PASS %0s: instr=%h imm=%h (%0d)", name, i, imm, $signed(imm));
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        // I-type: ADDI x1, x0, 5  -> imm = +5
        check(32'h00500093,  32'd5,         "ADDI +5");
        // I-type: ADDI x1, x0, -1 -> imm = -1
        check(32'hFFF00093,  32'hFFFFFFFF,  "ADDI -1");
        // I-type: LW x2, 8(x1)    -> imm = +8
        check(32'h0080A103,  32'd8,         "LW +8");
        // I-type: LW x2, -4(x1)   -> imm = -4
        check(32'hFFC0A103,  32'hFFFFFFFC,  "LW -4");

        // S-type: SW x2, 12(x1)   -> imm = +12
        check(32'h0020A623,  32'd12,        "SW +12");
        // S-type: SW x2, -8(x1)   -> imm = -8
        check(32'hFE20AC23,  32'hFFFFFFF8,  "SW -8");

        // B-type: BEQ x1, x2, +16 -> imm = +16
        check(32'h00208863,  32'd16,        "BEQ +16");
        // B-type: BEQ x1, x2, -8  -> imm = -8
        check(32'hFE208CE3,  32'hFFFFFFF8,  "BEQ -8");

        // Bit 0 of B-type immediate must be zero
        instr = 32'hFE208CE3; #1;
        if (imm[0] !== 1'b0) begin
            $display("FAIL: B-type imm[0] != 0"); errors = errors + 1;
        end else $display("PASS: B-type imm[0] == 0");
        instr = 32'h00208863; #1;
        if (imm[0] !== 1'b0) begin
            $display("FAIL: B-type imm[0] != 0"); errors = errors + 1;
        end else $display("PASS: B-type imm[0] == 0");

        // Other opcode (R-type ADD) -> 0
        check(32'h002081B3,  32'd0,         "ADD default");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule