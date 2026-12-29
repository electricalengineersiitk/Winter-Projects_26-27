// 3-bit signed subtractor using two's complement arithmetic
//
//   diff = A - B = A + (~B) + 1
//
// A, B and diff are 3-bit signed numbers (range -4 .. +3).
// The "+1" is fed in as the carry-in of the first full adder, and every
// bit of B is inverted with an XOR gate (b ^ 1 = ~b).
//
// overflow = 1 when the true result does not fit in 3 bits
//            (carry into MSB XOR carry out of MSB).

// 1-bit full adder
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

// 3-bit signed subtractor
module subtractor_3b (
    input  signed [2:0] A,
    input  signed [2:0] B,
    output signed [2:0] diff,
    output              cout,      // carry out of the MSB adder
    output              overflow   // signed overflow flag
);
    wire [2:0] b_inv;    // one's complement of B
    wire [1:0] c;        // internal carries

    assign b_inv = B ^ 3'b111;

    // carry-in of the first stage = 1  ->  ~B + 1 = -B (two's complement)
    full_adder_1b FA0 (.a(A[0]), .b(b_inv[0]), .cin(1'b1), .sum(diff[0]), .cout(c[0]));
    full_adder_1b FA1 (.a(A[1]), .b(b_inv[1]), .cin(c[0]), .sum(diff[1]), .cout(c[1]));
    full_adder_1b FA2 (.a(A[2]), .b(b_inv[2]), .cin(c[1]), .sum(diff[2]), .cout(cout));

    assign overflow = c[1] ^ cout;
endmodule
