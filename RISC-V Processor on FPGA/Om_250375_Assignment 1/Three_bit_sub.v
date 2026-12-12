module subtractor3 (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] diff,
    output              overflow
);
    wire [2:0] b_neg = ~B + 3'b001;
    assign diff = A + b_neg;
    assign overflow = (A[2] ^ B[2]) & (A[2] ^ diff[2]);
endmodule