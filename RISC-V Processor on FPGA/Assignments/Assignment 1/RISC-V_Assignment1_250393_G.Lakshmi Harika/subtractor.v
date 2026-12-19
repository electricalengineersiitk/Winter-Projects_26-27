
module subtractor (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [3:0] diff
);

    wire signed [3:0] A_ext;
    wire signed [3:0] B_ext;

    // Sign extension
    assign A_ext = {A[2], A};
    assign B_ext = {B[2], B};

    // Two's complement subtraction: A - B
    assign diff = A_ext + (~B_ext) + 4'b0001;

endmodule
