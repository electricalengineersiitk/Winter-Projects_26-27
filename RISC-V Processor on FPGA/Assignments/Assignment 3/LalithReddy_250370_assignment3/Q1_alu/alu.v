// 32-bit ALU: two operands in, one result out, plus a zero flag.
// Purely combinational (no clock). alu_ctrl codes are the ones from class.
module alu (
    input  [31:0] a, b,
    input  [3:0]  alu_ctrl,
    output reg [31:0] result,
    output zero
);
    // SRA helper: put 32 copies of the sign bit in front of a, shift the
    // 64-bit value right (zero fill), and keep the lower 32 bits.
    // The sign bits that get shifted in are therefore copies of a[31].
    wire [63:0] sra_ext = {{32{a[31]}}, a};

    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a + b;                    // ADD
            4'b0001: result = a + (~b) + 32'd1;         // SUB: a + (~b) + 1
            4'b0010: result = a & b;                    // AND
            4'b0011: result = a | b;                    // OR
            4'b0100: result = a ^ b;                    // XOR
            4'b0101: result = a << b[4:0];              // SLL: only b[4:0] used
            4'b0110: result = a >> b[4:0];              // SRL: zero fill
            4'b0111: result = sra_ext >> b[4:0];        // SRA: sign fill (lower 32 bits kept)
            // SLT (signed): if the sign bits differ, the negative one is smaller;
            // if they are equal, the plain bitwise (unsigned) comparison gives the right answer.
            4'b1000: result = (a[31] != b[31]) ? {31'b0, a[31]} : {31'b0, (a < b)};
            4'b1001: result = {31'b0, (a < b)};         // SLTU: unsigned compare
            default: result = 32'b0;                    // unsupported codes -> 0
        endcase
    end

    // zero flag: 1 when the result is all zeros
    assign zero = (result == 32'b0);
endmodule
