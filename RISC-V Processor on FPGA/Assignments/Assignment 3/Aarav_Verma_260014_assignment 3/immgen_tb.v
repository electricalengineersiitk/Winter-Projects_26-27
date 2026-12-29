module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors;

    immgen dut (instr, imm);

    task check;
        input [31:0] test_instr;
        input [31:0] expected;
        begin
            instr = test_instr;
            #1;
            if (imm !== expected) begin
                $display("FAIL: instr=0x%08h | got=0x%08h | exp=0x%08h", test_instr, imm, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        errors = 0;

        // I-type (OP-IMM, LOAD)
        check(32'h0050_0093, 32'h0000_0005); // addi x1, x0, 5
        check(32'hfff0_0093, 32'hffff_ffff); // addi x1, x0, -1
        check(32'hff01_a103, 32'hffff_fff0); // lw   x2, -16(x3)

        // S-type (STORE)
        check(32'h0220_a423, 32'h0000_0028); // sw   x2, 40(x1)
        check(32'hfe20_ae23, 32'hffff_fffc); // sw   x2, -4(x1)

        // B-type (BRANCH)
        check(32'h0020_8863, 32'h0000_0010); // beq  x1, x2, +16
        check(32'hfe20_8ee3, 32'hffff_fffc); // beq  x1, x2, -4

        // Default
        check(32'h0031_00b3, 32'h0000_0000); // add  x1, x2, x3
        check(32'h1234_50b7, 32'h0000_0000); // lui  x1, 0x12345
        check(32'h0140_00ef, 32'h0000_0000); // jal  x1, +20

        if (errors == 0)
            $display("PASS: immgen_tb passed all tests.");
        else
            $display("FAIL: immgen_tb had %0d error(s).", errors);

        $finish;
    end
endmodule