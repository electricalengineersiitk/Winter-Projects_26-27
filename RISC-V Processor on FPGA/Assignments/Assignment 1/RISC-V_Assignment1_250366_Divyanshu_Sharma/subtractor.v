module subtractor_3bit(a,b,diff);
input [2:0] a,b;
output [3:0] diff; // for cases like 3-(-4) it overflows in 3 bits
// a-b is same as a+(-b) , for -b we will take the 1's compl. and add 1
wire [3:0] a1,b1;
assign a1={a[2],a};// while extending bits , signed bit remains unchanged
assign b1=~{b[2],b};
assign diff=a1+b1+1;//extra 1 from 2's complement we add in 1's comple.
endmodule

