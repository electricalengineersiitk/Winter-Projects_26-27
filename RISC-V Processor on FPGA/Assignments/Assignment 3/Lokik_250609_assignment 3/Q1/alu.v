// 32-bit ALU for the RISC-V core
module alu (
    input  [31:0] a, b,
    input  [3:0]  alu_ctrl,
    output reg [31:0] result,
    output zero
);
    // shift amount is 0..31, so only the low 5 bits of b matter
    wire [4:0] shamt = b[4:0];

    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a + b;                                   // ADD
            4'b0001: result = a - b;                                   // SUB
            4'b0010: result = a & b;                                   // AND
            4'b0011: result = a | b;                                   // OR
            4'b0100: result = a ^ b;                                   // XOR
            4'b0101: result = a << shamt;                              // SLL
            4'b0110: result = a >> shamt;                              // SRL
            // >>> only keeps the sign bit if the operand is signed, hence $signed
            4'b0111: result = $signed(a) >>> shamt;                    // SRA
            // SLT and SLTU differ only in how 0xFFFFFFFF is read: -1 vs the largest value
            4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
            4'b1001: result = (a < b) ? 32'd1 : 32'd0;                 // SLTU
            default: result = 32'd0;                                   // unsupported
        endcase
    end

    // zero flag is just "is the result all zeros" (used by BEQ via SUB)
    assign zero = (result == 32'd0);
endmodule
