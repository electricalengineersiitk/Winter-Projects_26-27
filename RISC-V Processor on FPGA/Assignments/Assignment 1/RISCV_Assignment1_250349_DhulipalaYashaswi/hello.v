module sub3(a, b, x);
    input signed [2:0] a;
    input signed [2:0]b;
    output signed[3:0] x;
    assign x = a + ~b + 4'sb0001;

endmodule