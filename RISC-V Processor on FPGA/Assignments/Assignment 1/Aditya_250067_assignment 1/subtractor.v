module subtractor3 (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] diff,
    output              overflow
);
    wire [2:0] B_inv   = ~B;                   
    wire [3:0] sum_ext = {A[2], A} + {1'b0, B_inv} + 4'd1;  
    assign diff = sum_ext[2:0];

    
    assign overflow = (A[2] ^ B[2]) & (A[2] ^ diff[2]);
endmodule
