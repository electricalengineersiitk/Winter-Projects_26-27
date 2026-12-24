
module subtractor (
    input signed [2:0] A,
    input signed [2:0] B,
    output signed [3:0] Result
);

    assign Result = $signed({A[2], A}) - $signed({B[2], B});

endmodule
