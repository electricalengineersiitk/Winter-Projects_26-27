module subtractor_3bit (
    input  wire signed [2:0] a,
    input  wire signed [2:0] b,
    output wire signed [2:0] diff,
    output wire              overflow
);
    wire signed [3:0] a_ext = {a[2], a};
    wire signed [3:0] b_ext = {b[2], b};
    wire signed [3:0] sum   = a_ext + (~b_ext) + 4'sd1;

    assign diff = sum[2:0];
    assign overflow = (a[2] != b[2]) && (diff[2] != a[2]);
endmodule