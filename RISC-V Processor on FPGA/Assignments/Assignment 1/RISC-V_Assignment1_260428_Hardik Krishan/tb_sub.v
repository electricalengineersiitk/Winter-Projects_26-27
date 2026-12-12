`timescale 1ns/1ps
module tb_sub;
    reg signed [2:0] A, B;
    wire signed [2:0] d;
    sub uut (.A(A), .B(B), .d(d));
    initial begin
        $dumpfile("sub.vcd");
        $dumpvars(0, tb_sub);
        $monitor("time=%0t | A=%b (%0d) | B=%b (%0d) | d=%b (%0d)", $time, A, A, B, B, d, d);
        A = 3'b011; B = 3'b001; #10;
        A = 3'b001; B = 3'b110; #10;
        A = 3'b010; B = 3'b010; #10;
        A = 3'b110; B = 3'b110; #10;
        A = 3'b001; B = 3'b011; #10;
        A = 3'b110; B = 3'b001; #10;
        A = 3'b100; B = 3'b111; #10;
        $finish;
    end
endmodule
