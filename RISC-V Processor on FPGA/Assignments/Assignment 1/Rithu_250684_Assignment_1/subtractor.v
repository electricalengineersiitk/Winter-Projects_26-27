module subtractor_3bit (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] Diff,
    output              Overflow
);
    // A - B = A + (~B) + 1
    wire [2:0] B_inv = ~B;
    wire [3:0] sum   = {A[2], A} + {B_inv[2], B_inv} + 4'b0001;

    assign Diff     = sum[2:0];
    
    assign Overflow = sum[3] ^ sum[2];
endmodule