module subtractor_3 (
    input signed [2:0] a,
    input signed [2:0] b,
    output signed [3:0] out);
    wire signed [3:0] a2;
    wire signed [3:0] b2;
    assign a2 = {a[2], a};
    assign b2 = {b[2], b};
    assign out = a2 + (~b2) + 4'b0001;
endmodule
