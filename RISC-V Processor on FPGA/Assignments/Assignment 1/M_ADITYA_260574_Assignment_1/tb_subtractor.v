module tb;
reg signed [2:0] A, B;
wire signed [2:0] C;
sub uut(.A(A), .B(B), .C(C));

initial begin
$dumpfile("subtractor.vcd");
$dumpvars(0, tb);
$monitor("t=%0t A=%d B=%d C=%d", $time, A, B, C);

A =  3; B =  1; #10;
A =  2; B =  2; #10;
A =  1; B =  3; #10;
A = -2; B = -3; #10;
A =  3; B = -4; #10; //does not work as intended, improvements can be made? 7 wraps to -1
$finish;
end
endmodule