// Code your testbench here
// or browse Examples

`timescale 1ns/1ps

module RISC_V_subtractor_tb;

    reg signed [2:0] A, B;
    wire signed [3:0] S;

    RISC_V_subtractor uut (
        .A(A),
        .B(B),
        .S(S)
    );

    initial begin
      $dumpfile("subtractor.vcd");
$dumpvars(0, RISC_V_subtractor_tb);

        A = 3;
        B = -1;
        #10;
      $display("A=%d B=%d S=%d", A, B, S);

        A = 2;
        B = 2;
        #10;
      $display("A=%d B=%d S=%d", A, B, S);

        A = -3;
        B = 1;
        #10;
      $display("A=%d B=%d S=%d", A, B, S);

        $finish;
    end

endmodule
