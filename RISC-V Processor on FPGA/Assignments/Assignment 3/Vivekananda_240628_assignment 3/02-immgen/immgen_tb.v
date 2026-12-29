`timescale 1ns/1ps

module immgen_tb;
    reg [31:0] instr;
    wire signed [31:0] imm;
    wire [6:0] opcode = instr[6:0];
    integer case_number;

    immgen dut (.instr(instr), .imm(imm));

    task check;
        input [31:0] instruction;
        input signed [31:0] expected;
        begin
            instr = instruction;
            case_number = case_number + 1;
            #10;
            if (imm !== expected)
                $fatal(1, "instr=%h: immediate=%0d, expected %0d", instr, imm, expected);
            if (opcode == 7'b1100011 && imm[0] !== 1'b0)
                $fatal(1, "instr=%h: branch immediate bit 0 must be zero", instr);
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(1, immgen_tb);
        case_number = 0;

        check(32'h0250_8093,  32'sd37);    // addi x1, x1, 37
        check(32'hfdb0_8093, -32'sd37);    // addi x1, x1, -37
        check(32'h0241_a103,  32'sd36);    // lw x2, 36(x3)
        check(32'hfdc1_a103, -32'sd36);    // lw x2, -36(x3)
        check(32'h0221_a223,  32'sd36);    // sw x2, 36(x3)
        check(32'hfc21_ae23, -32'sd36);    // sw x2, -36(x3)
        check(32'h0020_8663,  32'sd12);    // beq x1, x2, +12
        check(32'hfe20_8ae3, -32'sd12);    // beq x1, x2, -12
        check(32'h0020_80e3,  32'sd2048);  // beq x1, x2, +2048 (instr[7] -> imm[11])
        check(32'h8020_8063, -32'sd4096);  // beq x1, x2, -4096
        check(32'h0020_81b3,  32'sd0);     // add x3, x1, x2 (unsupported opcode)
        check(32'hffff_ffff,  32'sd0);     // another unsupported opcode

        $display("PASS: %0d immediate checks", case_number);
        $finish;
    end
endmodule
