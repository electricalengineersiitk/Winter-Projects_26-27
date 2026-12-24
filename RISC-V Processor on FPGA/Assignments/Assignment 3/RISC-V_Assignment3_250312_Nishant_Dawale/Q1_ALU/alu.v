`timescale 1ns/1ps

// 32-bit ALU for the single-cycle RV32I core
//
//   alu_ctrl  operation
//   0000      ADD   a + b
//   0001      SUB   a - b
//   0010      AND   a & b
//   0011      OR    a | b
//   0100      XOR   a ^ b
//   0101      SLL   a << b[4:0]
//   0110      SRL   a >> b[4:0]            (logical: fills with 0)
//   0111      SRA   a >>> b[4:0]           (arithmetic: fills with sign bit)
//   1000      SLT   1 if a < b (signed)   else 0
//   1001      SLTU  1 if a < b (unsigned) else 0
//   others    result = 0
//
// zero = 1 when result == 0 (used by BEQ: SUB the operands, branch if zero).

module alu (
    input      [31:0] a, b,
    input      [3:0]  alu_ctrl,
    output reg [31:0] result,
    output            zero
);
    wire [4:0] shamt = b[4:0];   // RV32I uses only the lower 5 bits of the shift amount

    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a + b;                                       // ADD
            4'b0001: result = a - b;                                       // SUB
            4'b0010: result = a & b;                                       // AND
            4'b0011: result = a | b;                                       // OR
            4'b0100: result = a ^ b;                                       // XOR
            4'b0101: result = a << shamt;                                  // SLL
            4'b0110: result = a >> shamt;                                  // SRL
            4'b0111: result = $signed(a) >>> shamt;                        // SRA
            4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;   // SLT
            4'b1001: result = (a < b) ? 32'd1 : 32'd0;                     // SLTU
            default: result = 32'd0;                                       // unsupported
        endcase
    end

    assign zero = (result == 32'd0);
endmodule
