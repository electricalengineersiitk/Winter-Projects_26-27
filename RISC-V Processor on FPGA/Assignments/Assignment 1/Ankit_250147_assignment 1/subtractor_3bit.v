module full_adder_1b (
    input  a,
    input  b,
    input  cin,
    output sum,
    output cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule

// 3-bit signed subtractor using two's complement arithmetic: diff = A - B = A + (~B + 1)
module subtractor_3bit (
    input  signed [2:0] a,
    input  signed [2:0] b,
    output signed [2:0] diff,
    output              cout,
    output              overflow
);
    wire [2:0] b_inv;
    wire       c1, c2;

    assign b_inv = ~b;

    // Add A + (~B) + 1 using a 3-bit ripple-carry adder
    full_adder_1b fa0 (a[0], b_inv[0], 1'b1, diff[0], c1);
    full_adder_1b fa1 (a[1], b_inv[1], c1,   diff[1], c2);
    full_adder_1b fa2 (a[2], b_inv[2], c2,   diff[2], cout);

    // Signed two's complement overflow: carry into MSB != carry out of MSB
    assign overflow = c2 ^ cout;
endmodule
