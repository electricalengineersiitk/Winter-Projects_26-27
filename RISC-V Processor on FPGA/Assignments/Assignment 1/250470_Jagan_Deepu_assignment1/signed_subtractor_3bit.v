// 3-bit signed subtractor using two's complement arithmetic
// diff = A - B = A + (~B + 1), computed on 4 bits so no overflow occurs
module signed_subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [3:0] diff,   // range -7 to +7
    output              gt,     // A > B
    output              eq,     // A == B
    output              lt      // A < B
);

    // Step 1: sign-extend both inputs to 4 bits
    wire [3:0] A_ext = {A[2], A};
    wire [3:0] B_ext = {B[2], B};

    // Step 2: two's complement of B  ->  invert and add 1
    wire [3:0] B_neg = ~B_ext + 4'b0001;

    // Step 3: add A and (-B)
    assign diff = A_ext + B_neg;

    // Step 4: flags derived from the result
    assign eq = (diff == 4'b0000);
    assign lt = diff[3];                 // negative result  -> A < B
    assign gt = ~diff[3] & ~eq;          // positive, nonzero -> A > B

endmodule