module full_addr_1b (a, b, cin, out, cout);
    input  a, b, cin;
    output out, cout;
    assign out  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule

module sub_3b (diff, overflow, a3, b3);
    output signed [2:0] diff;
    output              overflow;
    input  signed [2:0] a3, b3;

    wire [2:0] b_inv;
    wire [2:0] c;

    assign b_inv = ~b3;

    full_addr_1b S0 (a3[0], b_inv[0], 1'b1, diff[0], c[0]);
    full_addr_1b S1 (a3[1], b_inv[1], c[0], diff[1], c[1]);
    full_addr_1b S2 (a3[2], b_inv[2], c[1], diff[2], c[2]);

    assign overflow = c[1] ^ c[2];
endmodule