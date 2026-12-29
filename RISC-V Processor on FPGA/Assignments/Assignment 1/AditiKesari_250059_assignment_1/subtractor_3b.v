module subtractor_3b (
    input  signed [2:0] a,
    input  signed [2:0] b,
    output signed [2:0] diff,
    output              overflow
);
    wire signed [3:0] result;   // one extra bit so we can detect overflow

    assign result   = a - b;            // 3-bit signed subtraction
    assign diff     = result[2:0];
    assign overflow = (result[3] != result[2]);  // result didn't fit in 3 signed bits
endmodule
