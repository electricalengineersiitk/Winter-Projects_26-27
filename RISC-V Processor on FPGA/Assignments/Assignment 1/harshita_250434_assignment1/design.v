// Code your design here
module RISC_V_subtractor (
    input signed [2:0] A,
    input signed [2:0] B,
    output signed [3:0] S
);

    assign S = {A[2], A} - {B[2], B};

endmodule