module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;            // inputs are reg
                                // outputs are wire

    immgen uut (instr, imm);   // unit under test

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, immgen_tb);
        $monitor("%0t: instr=%b imm=%0d | %h | %b", $time, instr, imm, imm, imm);
        // 1. I-type:
        instr = {12'd5,    5'd0, 3'b000, 5'd0, 7'b0010011}; #10; // +5
        instr = {-12'd5,   5'd0, 3'b000, 5'd0, 7'b0010011}; #10; // -5

        // 2. I-type:
        instr = {12'd16,   5'd0, 3'b010, 5'd0, 7'b0000011}; #10; // +16
        instr = {-12'd16,  5'd0, 3'b010, 5'd0, 7'b0000011}; #10; // -16

        // 3. S-type:
        // +12 = 12'b0000000_01100
        instr = {7'b0000000, 5'd0, 5'd0, 3'b010, 5'b01100, 7'b0100011}; #10; // +12
        // -12 = 12'b1111111_10100
        instr = {7'b1111111, 5'd0, 5'd0, 3'b010, 5'b10100, 7'b0100011}; #10; // -12

        // 4. B-type:
        // +8  = 13'b0_0_000000_0100_0
        instr = {1'b0, 6'b000000, 5'd0, 5'd0, 3'b000, 4'b0100, 1'b0, 7'b1100011}; #10; // +8  
        // -8  = 13'b1_1_111111_1100_0
        instr = {1'b1, 6'b111111, 5'd0, 5'd0, 3'b000, 4'b1100, 1'b1, 7'b1100011}; #10; // -8 

        // 5. Unsupported opcode
        instr = {7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}; #10; // 0

    end
endmodule