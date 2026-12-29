module full_addr_1b(
    input a,
    input b,
    input cin,
    output out,
    output cout
);
    assign out  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule

module subtractor(diff3, cout, overflow, a3, b3);
    input [2:0] a3, b3;
    output [2:0] diff3;
    output cout;
    output overflow;
    wire [1:0] internal_c;

    // A - B = A + (~B) + 1
    full_addr_1b S0 (a3[0], ~b3[0], 1'b1, diff3[0], internal_c[0]);
    full_addr_1b S1 (a3[1], ~b3[1], internal_c[0], diff3[1], internal_c[1]);
    full_addr_1b S2 (a3[2], ~b3[2], internal_c[1], diff3[2], cout);

    // Signed overflow occurs when carry-in to MSB != carry-out of MSB
    assign overflow = internal_c[1] ^ cout;
endmodule
