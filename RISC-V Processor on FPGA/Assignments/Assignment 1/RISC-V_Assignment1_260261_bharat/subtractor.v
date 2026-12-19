module full_adder(input x, input y, input cin, output sum, output cout);
assign sum = x^y^cin;
assign cout = (x&y) | (x&cin) | (y&cin);

endmodule



module subtractor(input [2:0] a, input [2:0] b, output [2:0] diff, output cout, output overflow );
wire c1,c2;

full_adder f0( .x(a[0]), .y(~b[0]), .cin(1'b1), .sum(diff[0]), .cout(c1));
full_adder f1( .x(a[1]), .y(~b[1]), .cin(c1), .sum(diff[1]), .cout(c2));
full_adder f2( .x(a[2]), .y(~b[2]), .cin(c2), .sum(diff[2]), .cout(cout));
assign overflow = c2 ^ cout;
endmodule