module full_adder (
    input  a, b, cin,
    output sum, cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

module subtractor_3bit (
    input  [2:0] A,
    input  [2:0] B,
    output [2:0] diff,
    output       cout,
    output       overflow
);
    wire [2:0] B_inv;
    wire       c0, c1;

    assign B_inv = ~B;

    full_adder fa0 ( .a(A[0]), .b(B_inv[0]), .cin(1'b1), .sum(diff[0]), .cout(c0)   );
    full_adder fa1 ( .a(A[1]), .b(B_inv[1]), .cin(c0),   .sum(diff[1]), .cout(c1)   );
    full_adder fa2 ( .a(A[2]), .b(B_inv[2]), .cin(c1),   .sum(diff[2]), .cout(cout) );

    assign overflow = c1 ^ cout;

endmodule
