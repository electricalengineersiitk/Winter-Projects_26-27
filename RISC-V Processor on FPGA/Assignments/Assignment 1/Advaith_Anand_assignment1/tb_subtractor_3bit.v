`timescale 1ns/1ps

module tb_subtractor_3bit;
    reg  signed [2:0] a, b;
    wire signed [2:0] c;
    wire overflow;
    integer i, j, diff, errors;
    reg exp_ov;

    subtractor_3bit dut(.a(a), .b(b), .c(c));

    initial begin
        $dumpfile("tb_subtractor_3bit.vcd");
        $dumpvars(0, tb_subtractor_3bit);
        a=3'd5; b=3'd2;
        #5;
        b=3'd7;
        #5;
        a=3'd7;
        #5
        b=3'd0;
                a=3'd3; b=3'd1;
        #5;
        a=3'd2; b=3'd2;
        #5;
        a=3'd1; b=3'd3;
        #5;
        a=3'd6; b=3'd6;
        #5;
        a=3'd5; b=3'd1;
        #5;
        a=3'd2; b=3'd7;
        #5;
        a=3'd3; b=3'd4;
        #5;
        a=3'd4; b=3'd1;
        #5;
        a=3'd0; b=3'd4;
        #5;
        a=3'd4; b=3'd4;
        #5;
        a=3'd0; b=3'd0;
        #5;
        $finish;  
    end
endmodule
