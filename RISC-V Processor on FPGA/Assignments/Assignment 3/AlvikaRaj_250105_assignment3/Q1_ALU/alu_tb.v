
`timescale 1ns/1ps

module alu_tb;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;

    wire [31:0] result;
    wire zero;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    task check;
        input [3:0] ctrl;
        input [31:0] av, bv;
        input [31:0] expected;

        begin
            alu_ctrl = ctrl;
            a = av;
            b = bv;
            #10;

            if (result !== expected)
                $display("FAIL ctrl=%b result=%h expected=%h",
                         ctrl, result, expected);
            else
                $display("PASS ctrl=%b result=%h zero=%b",
                         ctrl, result, zero);
        end
    endtask

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        check(4'b0000, 7, 5, 12);

        check(4'b0001, 9, 9, 0);

        check(4'b0010,
              32'hF0F00000, 32'h0FF00000,
              32'h00F00000);

        check(4'b0011,
              32'hF0000000, 32'h0000000F,
              32'hF000000F);

        check(4'b0100,
              32'hAAAA5555, 32'hFFFF0000,
              32'h55555555);

        check(4'b0101, 3, 2, 12);

        check(4'b0110,
              32'h80000000, 1,
              32'h40000000);

        check(4'b0111,
              32'hFFFFFFF8, 2,
              32'hFFFFFFFE);

        check(4'b1000,
              32'hFFFFFFFF, 1, 1);

        check(4'b1001,
              32'hFFFFFFFF, 1, 0);

        check(4'b1010, 1, 1, 0);

        #10;
        $finish;

    end

endmodule
