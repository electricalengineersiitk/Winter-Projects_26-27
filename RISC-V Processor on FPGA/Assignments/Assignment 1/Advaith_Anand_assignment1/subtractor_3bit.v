module subtractor_3bit(input [2:0] a, input [2:0] b, output [2:0] c);
    wire [2:0] bn;
    wire c1, c2, c3;
 
    assign bn = ~b;
   
 
    addr add1(a[0], bn[0], 1'b1, c[0], c1);
    addr add2(a[1], bn[1], c1,   c[1], c2);
    addr add3(a[2], bn[2], c2,   c[2], c3);
endmodule
 
module addr(input a, input b, input c, output d, output e);
    assign d = a ^ b ^ c;
    assign e = a & b | a & c | b & c;
endmodule
 
