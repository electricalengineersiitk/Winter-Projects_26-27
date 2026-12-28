module subtractor(A, B, diff);

    input signed [2:0] A;
    input signed [2:0] B;
    output signed [3:0] diff;

    assign diff = {A[2], A} - {B[2], B};

endmodule
