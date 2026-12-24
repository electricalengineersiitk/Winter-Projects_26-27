
`timescale 1ns/1ps
module immgen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    immgen mdl (
        .instr(instr),
        .imm(imm)
    );

    initial begin
         $dumpfile("immgen.vcd");
         $dumpvars(0, immgen_tb);
        // I-type: ADDI positive
        instr = {12'h00C, 5'd2, 3'b000, 5'd1, 7'b0010011};
        #10;
        if (imm == 32'd12)
            $display("PASS: ADDI positive");
        else
            $display("FAIL: ADDI positive");

        // I-type: ADDI negative
        instr = {12'hFFC, 5'd2, 3'b000, 5'd1, 7'b0010011};
        #10;
        if (imm == -32'd4)
            $display("PASS: ADDI negative");
        else
            $display("FAIL: ADDI negative");

        // I-type: LW positive
        instr = {12'h010, 5'd2, 3'b010, 5'd1, 7'b0000011};
        #10;
        if (imm == 32'd16)
            $display("PASS: LW positive");
        else
            $display("FAIL: LW positive");

        // I-type: LW negative
        instr = {12'hFF0, 5'd2, 3'b010, 5'd1, 7'b0000011};
        #10;
        if (imm == -32'd16)
            $display("PASS: LW negative");
        else
            $display("FAIL: LW negative");

        // S-type: SW positive
        instr = {7'b0000001, 5'd2, 5'd1, 3'b010,
                 5'b10100, 7'b0100011};
        #10;
        if (imm == 32'd20)
            $display("PASS: SW positive");
        else
            $display("FAIL: SW positive");

        // S-type: SW negative
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010,
                 5'b11000, 7'b0100011};
        #10;
        if (imm == -32'd8)
            $display("PASS: SW negative");
        else
            $display("FAIL: SW negative");

        // B-type: BEQ positive
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000,
                 4'b0100, 1'b0, 7'b1100011};
        #10;
        if (imm == 32'd8 && imm[0] == 0)
            $display("PASS: BEQ positive");
        else
            $display("FAIL: BEQ positive");

        // B-type: BEQ negative
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000,
                 4'b1100, 1'b1, 7'b1100011};
        #10;
        if (imm == -32'd8 && imm[0] == 0)
            $display("PASS: BEQ negative");
        else
            $display("FAIL: BEQ negative");

        // Unsupported opcode
        instr = 32'h00000033;
        #10;
        if (imm == 0)
            $display("PASS: Unsupported opcode");
        else
            $display("FAIL: Unsupported opcode");

        $finish;

    end

endmodule
