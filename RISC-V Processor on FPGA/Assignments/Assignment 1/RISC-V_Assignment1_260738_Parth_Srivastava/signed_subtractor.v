module sub (input [2:0] a, input [2:0] b, output [2:0] sub, output overflow);
    wire [2:0] e;
    wire c1, c2, cout;
    assign e = ~b;
    assign sub[0] = a[0]+e[0]+1;
    assign c1 = (a[0] & e[0]) | (e[0] & 1) | (1 & a[0]);
    assign sub[1] = a[1]+e[1]+c1;
    assign c2 = (a[1] & e[1]) | (e[1] & c1) | (c1 & a[1]);
    assign sub[2] = a[2]+e[2]+c2;
    assign cout = (a[2] & e[2]) | (e[2] & c2) | (c2 & a[2]);
    assign overflow = c2 ^ cout;

endmodule