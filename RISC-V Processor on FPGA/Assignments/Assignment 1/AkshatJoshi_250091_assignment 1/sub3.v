module sub3 (
    input  wire signed [2:0] in1,
    input  wire signed [2:0] in2,
    output wire signed [2:0] out,
    output wire              ovf
);
    wire signed [3:0] ext1;
    wire signed [3:0] ext2_comp;
    wire signed [3:0] total;

    assign ext1      = {in1[2], in1};
    assign ext2_comp = {~in2[2], ~in2} + 4'sd1;
    assign total     = ext1 + ext2_comp;

    assign out = total[2:0];
    assign ovf = (ext1[3] == ext2_comp[3]) && (out[2] != ext1[3]);
endmodule