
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

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        $display("Time | Control | A | B | Result | Zero");

        a = 10; b = 5; alu_ctrl = 4'b0000;
        #10;
        $display("%0t | ADD | %0d | %0d | %0d | %b", $time, a, b, result, zero);

        a = 10; b = 5; alu_ctrl = 4'b0001;
        #10;
        $display("%0t | SUB | %0d | %0d | %0d | %b", $time, a, b, result, zero);

        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0010;
        #10;
        $display("%0t | AND | %h", $time, result);

        alu_ctrl = 4'b0011;
        #10;
        $display("%0t | OR | %h", $time, result);

        alu_ctrl = 4'b0100;
        #10;
        $display("%0t | XOR | %h", $time, result);

        a = 8; b = 2; alu_ctrl = 4'b0101;
        #10;
        $display("%0t | SLL | %0d", $time, result);

        a = 32; b = 2; alu_ctrl = 4'b0110;
        #10;
        $display("%0t | SRL | %0d", $time, result);

        a = -32'sd16; b = 2; alu_ctrl = 4'b0111;
        #10;
        $display("%0t | SRA | %0d", $time, $signed(result));

        a = 32'hFFFFFFFF; b = 1; alu_ctrl = 4'b1000;
        #10;
        $display("%0t | SLT | %0d", $time, result);

        alu_ctrl = 4'b1001;
        #10;
        $display("%0t | SLTU | %0d", $time, result);

        a = 15; b = 15; alu_ctrl = 4'b0001;
        #10;
        $display("%0t | Equal SUB | %0d | Zero=%b", $time, result, zero);

        a = 10; b = 5; alu_ctrl = 4'b1010;
        #10;
        $display("%0t | Invalid | %0d | Zero=%b", $time, result, zero);

        $finish;

    end

endmodule
