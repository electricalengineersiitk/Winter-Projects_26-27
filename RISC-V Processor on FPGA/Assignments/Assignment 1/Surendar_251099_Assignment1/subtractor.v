module subtractor(input [2:0]a, input [2:0]b,output [3:0]diff);
    wire [3:0] a_ext = {a[2],a};
    wire [3:0] b_complement = ~{b[2],b};
    wire [3:0] b_neg;
    wire c1,c2,c3;

    assign b_neg[0]=~b_complement[0];
    assign b_neg[1] = b_complement[1]^b_complement[0];
    assign b_neg[2] = b_complement[2] ^ (b_complement[1] & b_complement[0]);
    assign b_neg[3] = b_complement[3] ^(b_complement[2] & b_complement[1] & b_complement[0]);

    assign diff[0] = a_ext[0] ^ b_neg[0];
    assign c1 = a_ext[0] & b_neg[0];

    assign diff[1] = a_ext[1] ^ b_neg[1] ^c1;
    assign c2 = (a_ext[1] & b_neg[1]) | (c1 & (a_ext[1] ^ b_neg[1]));

    assign diff[2] = a_ext[2] ^ b_neg[2] ^c2;
    assign c3 = (a_ext[2] & b_neg[2]) | (c2 & (a_ext[2] ^ b_neg[2]));

    assign diff[3] = a_ext[3] ^ b_neg[3] ^ c3;
endmodule

