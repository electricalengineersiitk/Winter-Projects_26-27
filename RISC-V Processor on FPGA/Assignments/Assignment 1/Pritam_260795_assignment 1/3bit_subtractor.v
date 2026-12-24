// 1-bit Full Adder submodule
module full_adder (
    input a,
    input b,
    input cin,
    output sum,
    output cout
);
    assign sum = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule

// 3-bit Signed Subtractor (A-B) using Two's Complement
module subtractor_3bit (
    input signed [2:0]A,
    input signed [2:0]B,
    output signed [2:0]Diff,
    output Overflow
);
    wire [2:0] B_inv;
    wire c1, c2, c3; //Internal carry wires

    assign B_inv = ~B;

    full_adder FA0(.a(A[0]), .b(B_inv[0]), .cin(1'b1), .sum(Diff[0]), .cout(c1));
    full_adder FA1(.a(A[1]), .b(B_inv[1]), .cin(c1), .sum(Diff[1]), .cout(c2));
    full_adder FA2(.a(A[2]), .b(B_inv[2]), .cin(c2), .sum(Diff[2]), .cout(c3));

    assign Overflow = c2 ^ c3; // check for overflow
endmodule