`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    // helper signals that only exist to make the waveform readable
    reg  signed [31:0] expected;   // value imm should have (signed so GTKWave can show decimal)
    reg  [31:0] test_name;         // short label shown as ASCII in GTKWave
    reg  [31:0] fmt;               // I / S / B / other
    integer errors;

    immgen dut (.instr(instr), .imm(imm));

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        errors = 0;

        // ADDI +10  ->  expected imm = 10
        test_name = "ADDI"; fmt = "I   "; instr = 32'h00A08293; expected = 10;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // ADDI -4  ->  expected imm = -4
        test_name = "ADDI"; fmt = "I   "; instr = 32'hFFC08293; expected = -4;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // ADDI +2047  ->  expected imm = 2047
        test_name = "ADDI"; fmt = "I   "; instr = 32'h7FF08293; expected = 2047;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // ADDI -2048  ->  expected imm = -2048
        test_name = "ADDI"; fmt = "I   "; instr = 32'h80008293; expected = -2048;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // LW +8  ->  expected imm = 8
        test_name = "LW  "; fmt = "I   "; instr = 32'h0080A283; expected = 8;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // LW -8  ->  expected imm = -8
        test_name = "LW  "; fmt = "I   "; instr = 32'hFF80A283; expected = -8;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // SW +8  ->  expected imm = 8
        test_name = "SW  "; fmt = "S   "; instr = 32'h0020A423; expected = 8;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // SW -8  ->  expected imm = -8
        test_name = "SW  "; fmt = "S   "; instr = 32'hFE20AC23; expected = -8;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // SW +100  ->  expected imm = 100
        test_name = "SW  "; fmt = "S   "; instr = 32'h0620A223; expected = 100;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // SW -100  ->  expected imm = -100
        test_name = "SW  "; fmt = "S   "; instr = 32'hF820AE23; expected = -100;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // BEQ +8  ->  expected imm = 8
        test_name = "BEQ "; fmt = "B   "; instr = 32'h00208463; expected = 8;
        #10;
        if (imm !== expected || imm[0] !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d  imm[0]=%b", test_name, instr, $signed(imm), imm[0]);

        // BEQ -8  ->  expected imm = -8
        test_name = "BEQ "; fmt = "B   "; instr = 32'hFE208CE3; expected = -8;
        #10;
        if (imm !== expected || imm[0] !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d  imm[0]=%b", test_name, instr, $signed(imm), imm[0]);

        // BEQ +1366  ->  expected imm = 1366
        test_name = "BEQ "; fmt = "B   "; instr = 32'h54208B63; expected = 1366;
        #10;
        if (imm !== expected || imm[0] !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d  imm[0]=%b", test_name, instr, $signed(imm), imm[0]);

        // BEQ -1366  ->  expected imm = -1366
        test_name = "BEQ "; fmt = "B   "; instr = 32'hAA2085E3; expected = -1366;
        #10;
        if (imm !== expected || imm[0] !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d  imm[0]=%b", test_name, instr, $signed(imm), imm[0]);

        // BEQ +4094  ->  expected imm = 4094
        test_name = "BEQ "; fmt = "B   "; instr = 32'h7E208FE3; expected = 4094;
        #10;
        if (imm !== expected || imm[0] !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d  imm[0]=%b", test_name, instr, $signed(imm), imm[0]);

        // BEQ -4096  ->  expected imm = -4096
        test_name = "BEQ "; fmt = "B   "; instr = 32'h80208063; expected = -4096;
        #10;
        if (imm !== expected || imm[0] !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d  imm[0]=%b", test_name, instr, $signed(imm), imm[0]);

        // ADD (R)  ->  expected imm = 0
        test_name = "ADD "; fmt = "O   "; instr = 32'h002081B3; expected = 0;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // LUI  ->  expected imm = 0
        test_name = "LUI "; fmt = "O   "; instr = 32'h123452B7; expected = 0;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        // JAL  ->  expected imm = 0
        test_name = "JAL "; fmt = "O   "; instr = 32'h008000EF; expected = 0;
        #10;
        if (imm !== expected) begin
            errors = errors + 1;
            $display("FAIL %s instr=%h imm=%0d (expected %0d)", test_name, instr, $signed(imm), expected);
        end else
            $display("PASS %s instr=%h imm=%0d", test_name, instr, $signed(imm));

        if (errors == 0) $display("ALL 19 IMMGEN TESTS PASSED");
        else             $display("%0d IMMGEN TEST(S) FAILED", errors);
        $finish;
    end
endmodule
