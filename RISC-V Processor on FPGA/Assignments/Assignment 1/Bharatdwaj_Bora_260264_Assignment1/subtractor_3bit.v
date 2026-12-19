module subtractor_3bit(
    input signed [2:0] x,
    input signed [2:0] y,
    output signed [2:0] diff,
    output overflow
);

    wire [2:0] twos_complement;
    assign twos_complement = ~y + 3'b001;
    assign diff = x + twos_complement;
    assign overflow = (x[2] ^ y[2]) & (x[2] ^ diff[2]);

endmodule
