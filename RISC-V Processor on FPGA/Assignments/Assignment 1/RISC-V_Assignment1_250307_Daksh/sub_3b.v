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

module sub_3b(
    input  signed [2:0] a,
    input  signed [2:0] b,
    output signed [2:0] diff
);
    wire [2:0] nb = ~b;
    wire [2:0] c;

    full_addr_1b S0 (.a(a[0]), .b(nb[0]), .cin(1'b1), .out(diff[0]), .cout(c[0]));
    full_addr_1b S1 (.a(a[1]), .b(nb[1]), .cin(c[0]), .out(diff[1]), .cout(c[1]));
    full_addr_1b S2 (.a(a[2]), .b(nb[2]), .cin(c[1]), .out(diff[2]), .cout(c[2]));
endmodule
