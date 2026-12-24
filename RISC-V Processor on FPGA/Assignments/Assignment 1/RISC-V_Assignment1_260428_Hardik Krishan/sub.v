module sub (
    input  [2:0] A, B, output [2:0] d);
    assign d = A + (~B) + 1'b1;
endmodule

