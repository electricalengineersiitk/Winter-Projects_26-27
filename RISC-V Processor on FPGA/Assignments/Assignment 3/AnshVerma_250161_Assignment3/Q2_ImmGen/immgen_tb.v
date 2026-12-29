
`timescale 1ns/1ps

module immgen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    immgen uut(instr, imm);

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        $monitor("Time=%0t instr=%h imm=%h", $time, instr, imm);

        // ADDI
        instr = {12'd12, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;

        instr = {12'hFF8, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;

        // LW
        instr = {12'd24, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;

        instr = {12'hFF0, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;

        // SW
        instr = {7'h01, 5'd3, 5'd1, 3'b010, 5'h04, 7'b0100011};
        #10;

        instr = {7'h7F, 5'd3, 5'd1, 3'b010, 5'h10, 7'b0100011};
        #10;

        // BEQ
        instr = {1'b0, 6'b000000, 5'd3, 5'd1,
                 3'b000, 4'b1000, 1'b0, 7'b1100011};
        #10;

        instr = {1'b1, 6'b111111, 5'd3, 5'd1,
                 3'b000, 4'b1000, 1'b1, 7'b1100011};
        #10;

        // Unsupported opcode
        instr = 32'h0000007F;
        #10;

        $finish;
    end

endmodule
