module subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] diff,
    output              overflow
);
    wire [2:0] B_twos_comp;

    // Two's complement of B: bitwise invert and add 1
    assign B_twos_comp = ~B + 3'b001;

    // A - B = A + (-B)
    assign diff = A + B_twos_comp;

    // Overflow occurs when A and B have opposite signs
    // and the result's sign differs from A's sign
    assign overflow = (A[2] != B[2]) && (diff[2] != A[2]);
endmodule