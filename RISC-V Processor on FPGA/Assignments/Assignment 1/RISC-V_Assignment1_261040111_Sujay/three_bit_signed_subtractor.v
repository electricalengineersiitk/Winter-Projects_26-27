`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Author Name - Sujay Kandalkar
// Create Date: 11.12.2026 23:23:27
// Design Name: 
// Module Name: three_bit_signed_subtractor
// Target Devices: 
//////////////////////////////////////////////////////////////////////////////////


//Full Adder module
module full_adder_1_bit(
    input a,
    input b,
    input c_in,
    output sum,
    output cout 
);

assign sum = a^b^c_in;
assign cout = (a&b)|(c_in&(a^b));
endmodule



//3bit signed (2'complement)
module three_bit_signed_subtractor(
input signed [2:0] a,b,
output signed [2:0] diff,
output c_out,
output overflow
);
//wure declarations
wire [2:0] b_inv; 
wire c1,c2;

assign b_inv = ~b;

full_adder_1_bit FA0 (.a(a[0]), .b(b_inv[0]), .c_in(1'b1), .sum(diff[0]), .cout(c1));
full_adder_1_bit FA1 (.a(a[1]), .b(b_inv[1]), .c_in(c1), .sum(diff[1]), .cout(c2));
full_adder_1_bit FA2 (.a(a[2]), .b(b_inv[2]), .c_in(c2), .sum(diff[2]), .cout(c_out));

assign overflow = c2^c_out;

endmodule
