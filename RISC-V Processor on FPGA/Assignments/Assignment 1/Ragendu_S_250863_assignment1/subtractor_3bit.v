module subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] Diff,
    output              Overflow
);
    wire [2:0] B_comp;
    wire [3:0] sum_ext;

    assign B_comp  = ~B + 3'b001;

    assign sum_ext = {1'b0, A} + {1'b0, B_comp};
    assign Diff    = sum_ext[2:0];

    assign Overflow = (A[2] ^ B[2]) & (A[2] ^ Diff[2]);

endmodule
