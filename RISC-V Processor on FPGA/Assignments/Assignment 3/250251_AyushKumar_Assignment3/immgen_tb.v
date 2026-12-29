module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // 1. I-type (ADDI):
        instr = 32'b000000001010_00001_000_00101_0010011; #10; // imm = +10

        // 2. I-type (LW):
        instr = 32'b111111111100_00001_010_00101_0000011; #10; // imm = -4

        // 3. S-type (SW):
        instr = 32'b0000000_00010_00001_010_01000_0100011; #10; // imm = +8

        // 4. S-type (SW):
        instr = 32'b1111111_00010_00001_010_11000_0100011; #10; // imm = -8

        // 5. B-type (BEQ):
        instr = 32'b0_000000_00010_00001_000_0100_0_1100011; #10; // imm = +8

        // 6. B-type (BEQ):
        instr = 32'b1_111111_00010_00001_000_1100_1_1100011; #10; // imm = -8

        // 7. Other opcode
        instr = 32'b0000000_00010_00001_000_00011_0110011; #10; // imm = 0

        $finish;
    end
endmodule