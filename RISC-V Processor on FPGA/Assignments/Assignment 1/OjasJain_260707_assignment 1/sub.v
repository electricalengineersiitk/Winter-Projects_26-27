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

module add_3b(
    input  wire [2:0] a,
    input  wire [2:0] b,
    input  wire [0:0] cin,
    output wire [2:0] sum,
    output wire [0:0] carry_overflow
);

    wire [1:0] internal_c;
    wire carry_out;
    full_addr_1b b1 (a[0],b[0],cin[0],sum[0],internal_c[0]);
    full_addr_1b b2 (a[1],b[1],internal_c[0],sum[1],internal_c[1]);
    full_addr_1b b3 (a[2],b[2],internal_c[1],sum[2],carry_out);
    assign carry_overflow = carry_out ^ internal_c[1];
endmodule

module invert(
    input wire [2:0]a,
    output wire [2:0]inverted
);
    assign inverted = ~a;
endmodule

module subtract(
    input wire signed [2:0]a,
    input wire signed [2:0]b,
    output wire signed [2:0]sub,
    output wire [0:0] carry_overflow
);

    // does a - b by computing 2s compliment of b
    // final is a + ~b + 1 where ~b + 1 = -b

    wire [2:0]inverted_b;
    invert inv_b(b,inverted_b);
    add_3b sub_2s_compliment(a,inverted_b,1'b1,sub,carry_overflow);
endmodule
