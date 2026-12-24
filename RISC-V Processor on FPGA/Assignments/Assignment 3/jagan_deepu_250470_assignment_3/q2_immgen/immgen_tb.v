`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    integer errors;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    task check_imm;
        input [31:0]     in_instr;
        input [31:0]     exp_imm;
        input            check_lsb_zero;
        input [8*28-1:0] label;
        begin
            instr = in_instr;
            #10;
            if (imm !== exp_imm) begin
                $display("[FAIL] %0s | instr=0x%08h | got=0x%08h (%0d) | exp=0x%08h (%0d)",
                         label, instr, imm, $signed(imm), exp_imm, $signed(exp_imm));
                errors = errors + 1;
            end else if (check_lsb_zero && (imm[0] !== 1'b0)) begin
                $display("[FAIL] %0s | B-type imm[0] is not 0! got=0x%08h", label, imm);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | instr=0x%08h | imm=0x%08h (%0d) | lsb=%b",
                         label, instr, imm, $signed(imm), imm[0]);
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        errors = 0;

        // I-type: ADDI (opcode 0010011)
        check_imm(32'h0191_0093, 32'h0000_0019, 1'b0, "I-type ADDI (+25)");
        check_imm(32'hFF41_0093, 32'hFFFF_FFF4, 1'b0, "I-type ADDI (-12)");

        // I-type: LW (opcode 0000011)
        check_imm(32'h0101_2283, 32'h0000_0010, 1'b0, "I-type LW (+16)");
        check_imm(32'hFEC1_2603, 32'hFFFF_FFEC, 1'b0, "I-type LW (-20)");

        // S-type: SW (opcode 0100011)
        check_imm(32'h0232_2223, 32'h0000_0024, 1'b0, "S-type SW (+36)");
        check_imm(32'hFF5B_2C23, 32'hFFFF_FFF8, 1'b0, "S-type SW (-8)");

        // B-type: BEQ (opcode 1100011) - explicitly verify imm[0] == 0
        check_imm(32'h0220_8263, 32'h0000_0024, 1'b1, "B-type BEQ (+36)");
        check_imm(32'h0000_02E3, 32'h0000_0804, 1'b1, "B-type BEQ (+2052, imm[11]=1)");
        check_imm(32'hFEF7_04E3, 32'hFFFF_FFE8, 1'b1, "B-type BEQ (-24)");

        // Other / unsupported opcodes -> must return 0
        check_imm(32'h0031_00B3, 32'h0000_0000, 1'b0, "Other: R-type ADD");
        check_imm(32'h1234_50B7, 32'h0000_0000, 1'b0, "Other: U-type LUI");
        check_imm(32'h800F_F0EF, 32'h0000_0000, 1'b0, "Other: J-type JAL");

        if (errors == 0)
            $display("\nALL IMMGEN TESTS PASSED (0 errors).");
        else
            $display("\nIMMGEN TESTBENCH FAILED with %0d error(s).", errors);

        $finish;
    end
endmodule
