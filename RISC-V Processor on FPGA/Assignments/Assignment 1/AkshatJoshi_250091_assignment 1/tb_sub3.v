`timescale 1ns/1ps

module tb_sub3;
    reg  signed [2:0] in1;
    reg  signed [2:0] in2;
    wire signed [2:0] out;
    wire              ovf;

    sub3 dut (
        .in1(in1),
        .in2(in2),
        .out(out),
        .ovf(ovf)
    );

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_sub3);

        // in1 > in2: 3 - 1 = 2
        in1 = 3'sd3;  in2 = 3'sd1;  #10;
        $display("t=%0t | in1=%0d (%b) in2=%0d (%b) -> out=%0d (%b), ovf=%b", $time, in1, in1, in2, in2, out, out, ovf);

        // in1 = in2: -2 - (-2) = 0
        in1 = -3'sd2; in2 = -3'sd2; #10;
        $display("t=%0t | in1=%0d (%b) in2=%0d (%b) -> out=%0d (%b), ovf=%b", $time, in1, in1, in2, in2, out, out, ovf);

        // in1 < in2: -3 - 0 = -3
        in1 = -3'sd3; in2 = 3'sd0;  #10;
        $display("t=%0t | in1=%0d (%b) in2=%0d (%b) -> out=%0d (%b), ovf=%b", $time, in1, in1, in2, in2, out, out, ovf);

        // another in1 > in2: 0 - (-3) = 3
        in1 = 3'sd0;  in2 = -3'sd3; #10;
        $display("t=%0t | in1=%0d (%b) in2=%0d (%b) -> out=%0d (%b), ovf=%b", $time, in1, in1, in2, in2, out, out, ovf);

        // another in1 < in2: 1 - 3 = -2
        in1 = 3'sd1;  in2 = 3'sd3;  #10;
        $display("t=%0t | in1=%0d (%b) in2=%0d (%b) -> out=%0d (%b), ovf=%b", $time, in1, in1, in2, in2, out, out, ovf);

        $finish;
    end
endmodule