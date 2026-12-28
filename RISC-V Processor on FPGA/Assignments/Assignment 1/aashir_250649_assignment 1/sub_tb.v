module tb_subtractor_3;
    reg  signed [2:0] a;
    reg  signed [2:0] b;
    wire signed [3:0] out;
    subtractor_3 dut (
        .a(a),
        .b(b),
        .out(out)
    );

    initial begin
        $dumpfile("generated.vcd");
        $dumpvars(0, tb_subtractor_3);
        $monitor("time=%0t a=%0d b=%0d out=%0d", $time, a, b, out);
        a = 3;  b = 1;  #10;
        a = 2;  b = -3; #10;
        a = 2;  b = 2;  #10;
        a = -4; b = -4; #10;
        a = 1;  b = 3;  #10;
        a = -3; b = 2;  #10;

        $finish;
    end
endmodule