`timescale 1ns/1ps

// Self-checking testbench for the immediate generator.
// Uses real RV32I machine code (assembly shown in each comment).
//   * positive and negative immediates for I (ADDI, LW), S (SW) and B (BEQ),
//     including the largest and smallest value each format can hold
//   * bit 0 of every B-type immediate is checked to be 0
//   * other opcodes (R-type, LUI, JAL, ...) must give 0
//
// "fmt" is an ASCII label for GTKWave: right-click it -> Data Format -> ASCII.

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    wire        imm_bit0 = imm[0];   // must stay 0 for B-type

    reg  [8*4-1:0] fmt;      // instruction format, shown as ASCII in GTKWave
    integer errors = 0, tests = 0;

    immgen dut (.instr(instr), .imm(imm));

    task check(input [8*4-1:0] name, input [31:0] code, input [31:0] exp_imm);
        begin
            fmt = name; instr = code;
            #10;
            tests = tests + 1;
            if (imm !== exp_imm) begin
                errors = errors + 1;
                $display("FAIL %-4s instr=%h imm=%h (%0d)  expected %h (%0d)",
                         name, instr, imm, $signed(imm), exp_imm, $signed(exp_imm));
            end else
                $display("PASS %-4s instr=%h imm=%h (%0d)",
                         name, instr, imm, $signed(imm));
            if (name == "B" && imm[0] !== 1'b0) begin
                errors = errors + 1;
                $display("FAIL B-type imm[0] is not 0");
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // ---------------- I-type: ADDI ----------------
        check("I", 32'h00500093, 32'h0000_0005);   // addi x1, x0, 5
        check("I", 32'hFFF10093, 32'hFFFF_FFFF);   // addi x1, x2, -1
        check("I", 32'h7FF30293, 32'h0000_07FF);   // addi x5, x6, 2047   (max)
        check("I", 32'h80030293, 32'hFFFF_F800);   // addi x5, x6, -2048  (min)
        // ---------------- I-type: LW ------------------
        check("I", 32'h00812283, 32'h0000_0008);   // lw x5, 8(x2)
        check("I", 32'hFFC1A383, 32'hFFFF_FFFC);   // lw x7, -4(x3)

        // ---------------- S-type: SW ------------------
        check("S", 32'h00512623, 32'h0000_000C);   // sw x5, 12(x2)
        check("S", 32'hFE612C23, 32'hFFFF_FFF8);   // sw x6, -8(x2)
        check("S", 32'h7E70AFA3, 32'h0000_07FF);   // sw x7, 2047(x1)   (max)
        check("S", 32'h8070A023, 32'hFFFF_F800);   // sw x7, -2048(x1)  (min)

        // ---------------- B-type: BEQ -----------------
        check("B", 32'h00208863, 32'h0000_0010);   // beq x1, x2, 16
        check("B", 32'hFE2088E3, 32'hFFFF_FFF0);   // beq x1, x2, -16
        check("B", 32'h000000E3, 32'h0000_0800);   // beq x0, x0, 2048  (imm[11] from instr[7])
        check("B", 32'h7E418FE3, 32'h0000_0FFE);   // beq x3, x4, 4094  (max)
        check("B", 32'h80418063, 32'hFFFF_F000);   // beq x3, x4, -4096 (min)
        check("B", 32'hFE208FE3, 32'hFFFF_FFFE);   // beq x1, x2, -2
        check("B", 32'hFFFFFFE3, 32'hFFFF_FFFE);   // all ones except opcode: bit 0 still 0

        // ---------------- other opcodes -> 0 ----------
        check("R",   32'h003100B3, 32'd0);         // add x1, x2, x3
        check("R",   32'h40310133, 32'd0);         // sub x2, x2, x3   (instr[31]=0, funct7 bit 30 set)
        check("U",   32'h123450B7, 32'd0);         // lui x1, 0x12345
        check("J",   32'h008000EF, 32'd0);         // jal x1, 8
        check("NONE",32'hFFFFFFFF, 32'd0);         // invalid opcode 1111111

        #10;
        if (errors == 0) $display("ALL %0d TESTS PASSED", tests);
        else             $display("%0d ERROR(S) in %0d tests", errors, tests);
        $finish;
    end
endmodule
