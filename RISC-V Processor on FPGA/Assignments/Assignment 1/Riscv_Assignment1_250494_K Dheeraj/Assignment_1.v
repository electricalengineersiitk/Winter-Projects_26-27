module full_adder (a, b, c, sum, cy);
    input  a, b, c;
    output sum, cy;
    assign sum = a ^ b ^ c;
    assign cy  = (a & b) | (b & c) | (c & a);
endmodule
module subtracter(a,b,y,cout);
 input [2:0]a;
 input [2:0]b;
 output [2:0]y;
 output cout;
 wire[2:0] k ;
 wire c1,c2;
 assign k = ~b + 3'b001;
   full_adder f0(a[0],k[0],1'b0,y[0],c1);
   full_adder f1(a[1],k[1],c1,y[1],c2);
   full_adder f2(a[2],k[2],c2,y[2],cout);
 endmodule