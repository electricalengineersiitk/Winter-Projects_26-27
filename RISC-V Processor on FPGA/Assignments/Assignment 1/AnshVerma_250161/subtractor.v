
module subtractor (
    input signed [2:0] A,
    input signed [2:0] B,
    output signed [3:0] diff,
    output gt,
    output eq,
    output lt
);

    wire signed [3:0] A_ext;
    wire signed [3:0] B_ext;
    wire signed [3:0] B_neg;

    assign A_ext = {A[2], A};
    assign B_ext = {B[2], B};

    assign B_neg = ~B_ext + 4'b0001;

    assign diff = A_ext + B_neg;

    assign gt = (A > B);
    assign eq = (A == B);
    assign lt = (A < B);

endmodule
