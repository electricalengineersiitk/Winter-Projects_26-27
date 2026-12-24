`timescale 1ns/1ps

module immgen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    // Instantiate Immediate Generator
    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin

        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        $display("-----------------------------------");
        $display("Immediate Generator Testbench");
        $display("-----------------------------------");

        // TEST 1: I-type ADDI, positive immediate (+10)
        instr = {12'h00A, 5'd1, 3'b000,
                 5'd2, 7'b0010011};
        #10;
        $display("ADDI +10: imm=%h, decimal=%0d",
                 imm, $signed(imm));
        if (imm !== 32'h0000000A)
            $display("ERROR: ADDI +10");

        // TEST 2: I-type ADDI, negative immediate (-10)
        instr = {12'hFF6, 5'd1, 3'b000,
                 5'd2, 7'b0010011};
        #10;
        $display("ADDI -10: imm=%h, decimal=%0d",
                 imm, $signed(imm));
        if (imm !== 32'hFFFFFFF6)
            $display("ERROR: ADDI -10");

        // TEST 3: I-type LW, positive immediate (+10)
        instr = {12'h00A, 5'd1, 3'b010,
                 5'd2, 7'b0000011};
        #10;
        $display("LW +10: imm=%h", imm);
        if (imm !== 32'h0000000A)
            $display("ERROR: LW +10");

        // TEST 4: I-type LW, negative immediate (-10)
        instr = {12'hFF6, 5'd1, 3'b010,
                 5'd2, 7'b0000011};
        #10;
        $display("LW -10: imm=%h", imm);
        if (imm !== 32'hFFFFFFF6)
            $display("ERROR: LW -10");

        // TEST 5: S-type SW, positive immediate (+20)
        instr = {7'b0000000, 5'd2, 5'd1,
                 3'b010, 5'd20, 7'b0100011};
        #10;
        $display("SW +20: imm=%h, decimal=%0d",
                 imm, $signed(imm));
        if (imm !== 32'h00000014)
            $display("ERROR: SW +20");

        // TEST 6: S-type SW, negative immediate (-20)
        instr = {7'b1111111, 5'd2, 5'd1,
                 3'b010, 5'd12, 7'b0100011};
        #10;
        $display("SW -20: imm=%h, decimal=%0d",
                 imm, $signed(imm));
        if (imm !== 32'hFFFFFFEC)
            $display("ERROR: SW -20");

        // TEST 7: B-type BEQ, positive immediate (+16)
        instr = {1'b0, 6'b000000, 5'd2, 5'd1,
                 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;
        $display("BEQ +16: imm=%h, bit0=%b",
                 imm, imm[0]);
        if (imm !== 32'h00000010)
            $display("ERROR: BEQ +16");
        if (imm[0] !== 1'b0)
            $display("ERROR: BEQ bit 0");

        // TEST 8: B-type BEQ, negative immediate (-16)
        instr = {1'b1, 6'b111111, 5'd2, 5'd1,
                 3'b000, 4'b1000, 1'b1, 7'b1100011};
        #10;
        $display("BEQ -16: imm=%h, bit0=%b",
                 imm, imm[0]);
        if (imm !== 32'hFFFFFFF0)
            $display("ERROR: BEQ -16");
        if (imm[0] !== 1'b0)
            $display("ERROR: BEQ bit 0");

        // TEST 9: Unsupported opcode
        instr = {25'b0, 7'b1111111};
        #10;
        $display("Unsupported opcode: imm=%h", imm);
        if (imm !== 32'b0)
            $display("ERROR: Unsupported opcode");

        #10;
        $display("-----------------------------------");
        $display("Immediate Generator Testbench Completed");
        $display("-----------------------------------");

        $finish;

    end

endmodule