
module subtractor(
    input signed [2:0] A,
    input signed [2:0] B,
    output signed [3:0] D
);

    assign D = A - B;

endmodule
