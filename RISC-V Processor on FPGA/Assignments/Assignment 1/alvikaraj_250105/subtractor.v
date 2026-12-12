module subtractor (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [3:0] diff
);

    // Sign extend both 3-bit inputs to 4 bits
    wire signed [3:0] A_ext;
    wire signed [3:0] B_ext;

    assign A_ext = {A[2], A};
    assign B_ext = {B[2], B};

    // Perform subtraction using two's complement arithmetic
    assign diff = A_ext - B_ext;

endmodule
