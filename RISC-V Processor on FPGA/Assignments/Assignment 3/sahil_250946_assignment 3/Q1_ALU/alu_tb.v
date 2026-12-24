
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

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        a = 10; b = 5; alu_ctrl = 4'b0000;
        #10;

        // SUB
        a = 10; b = 5; alu_ctrl = 4'b0001;
        #10;

        // AND
        a = 10; b = 5; alu_ctrl = 4'b0010;
        #10;

        // OR
        a = 10; b = 5; alu_ctrl = 4'b0011;
        #10;

        // XOR
        a = 10; b = 5; alu_ctrl = 4'b0100;
        #10;

        // SLL
        a = 3; b = 2; alu_ctrl = 4'b0101;
        #10;

        // SRL
        a = 16; b = 2; alu_ctrl = 4'b0110;
        #10;

        // SRA: negative operand
        a = 32'hFFFFFFF0; b = 2; alu_ctrl = 4'b0111;
        #10;

        // SLT: signed comparison (-1 < +1)
        a = 32'hFFFFFFFF; b = 1; alu_ctrl = 4'b1000;
        #10;

        // SLTU: unsigned comparison
        a = 32'hFFFFFFFF; b = 1; alu_ctrl = 4'b1001;
        #10;

        // Equal operands: zero flag
        a = 15; b = 15; alu_ctrl = 4'b0001;
        #10;

        // Unsupported control code
        a = 10; b = 5; alu_ctrl = 4'b1010;
        #10;

        $finish;

    end

    initial begin
        $monitor("Time=%0t CTRL=%b A=%h B=%h RESULT=%h ZERO=%b",
                 $time, alu_ctrl, a, b, result, zero);
    end

endmodule
