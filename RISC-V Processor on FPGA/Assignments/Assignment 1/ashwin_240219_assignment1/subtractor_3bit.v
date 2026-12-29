module subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [3:0] diff
);
    wire [3:0] A_ext = {A[2], A};
    wire [3:0] B_ext = {B[2], B};
    wire [3:0] B_neg = ~B_ext + 4'b0001;

    assign diff = A_ext + B_neg;
endmodule
