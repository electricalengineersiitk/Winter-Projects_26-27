`timescale 1ns/1ps

module sub3_tb();
    reg signed[2:0] a;
    reg signed [2:0]b;
    wire signed [3:0]x;

    sub3 dut (.a(a), .b(b), .x(x));

    initial begin
        $dumpfile("hello.vcd");
        $dumpvars(0, sub3_tb);
        a =3; b=1;
        #10;
        a=2; b=2;
        #10;
        a=-3; b=3;
        #10;
        $finish;
    end

endmodule