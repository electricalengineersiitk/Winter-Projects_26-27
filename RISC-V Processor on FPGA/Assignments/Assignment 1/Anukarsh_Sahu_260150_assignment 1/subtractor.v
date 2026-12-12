module subtractor (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [3:0] difference
);
    // Sign-extend both operands to 4 bits before subtracting.
    assign difference = {A[2], A} - {B[2], B};
endmodule