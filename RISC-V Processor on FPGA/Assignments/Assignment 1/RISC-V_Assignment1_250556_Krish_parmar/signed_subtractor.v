`timescale 1ns/1ps

module signed_subtractor (
    input  wire signed [2:0] a,
    input  wire signed [2:0] b,
    output wire signed [3:0] difference
);
    // Sign-extend both operands before two's-complement subtraction.
    assign difference = {a[2], a} - {b[2], b};
endmodule
