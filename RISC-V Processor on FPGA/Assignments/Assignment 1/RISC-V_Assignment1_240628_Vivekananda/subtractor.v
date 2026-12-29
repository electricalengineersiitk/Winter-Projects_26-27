`timescale 1ns/1ps

module subtractor (
    input  signed [2:0] a, b,
    output signed [2:0] difference,
    output              overflow
);
    // Extend both signs before taking the two's complement of b.
    wire signed [3:0] a_extended = {a[2], a};
    wire signed [3:0] b_extended = {b[2], b};
    wire signed [3:0] exact_difference = a_extended + (~b_extended + 4'd1);

    assign difference = exact_difference[2:0];
    assign overflow = exact_difference[3] ^ exact_difference[2];
endmodule
