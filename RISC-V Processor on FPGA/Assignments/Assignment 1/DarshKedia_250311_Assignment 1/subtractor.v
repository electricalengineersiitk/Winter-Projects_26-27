module subtractor (
    input  signed [2:0] a,
    input  signed [2:0] b,
    output signed [3:0] diff
);

    assign diff = a + (~b) + 1;

endmodule
