// 3-bit signed subtractor using two's complement: diff = A - B = A + (~B) + 1
module subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] diff,
    output              overflow,  // 1 if true result is outside -4..3
    output              gt,        // A > B
    output              eq,        // A == B
    output              lt         // A < B
);
    wire [2:0] b_inv  = ~B;                 // one's complement of B
    wire [2:0] b_2c   = b_inv + 3'b001;     // two's complement of B (= -B)
    assign diff = A + b_2c;

    // Overflow: operands have different signs and result sign differs from A
    assign overflow = (A[2] ^ B[2]) & (diff[2] ^ A[2]);

    // Correct signed comparison (sign bit corrected by overflow)
    wire neg = diff[2] ^ overflow;
    assign eq = (A == B);
    assign lt = neg & ~eq;
    assign gt = ~neg & ~eq;
endmodule
