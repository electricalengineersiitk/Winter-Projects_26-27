module full_addr_1b (
    input  a,
    input  b,
    input  cin,
    output out,
    output cout
);
    assign out  = a ^ b ^ cin;
    assign cout = (a & b) | (b&cin) | (cin&a);
endmodule

module subtractor_3b_twos_comp(
    output [2:0] diff,
    output cout,
    output overflow,
    input [2:0] a3,
    input [2:0] b3);

    wire [1:0] internal_c;

    full_addr_1b A0 (a3[0], ~b3[0], 1'b1,          diff[0], internal_c[0]);
    full_addr_1b A1 (a3[1], ~b3[1], internal_c[0], diff[1], internal_c[1]);
    full_addr_1b A2 (a3[2], ~b3[2], internal_c[1], diff[2], cout);

    assign overflow = internal_c[1] ^ cout;
endmodule
