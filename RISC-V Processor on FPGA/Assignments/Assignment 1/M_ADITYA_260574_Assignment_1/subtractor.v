module sub(input signed [2:0] A, input signed [2:0] B, output signed [2:0] C);
assign C = A + (~B) + 3'b001; // (-B) = (~B) + 1
endmodule