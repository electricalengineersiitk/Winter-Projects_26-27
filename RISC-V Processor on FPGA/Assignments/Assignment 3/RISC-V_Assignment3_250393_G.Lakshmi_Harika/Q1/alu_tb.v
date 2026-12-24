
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
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0010;
        #10;

        // OR
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0011;
        #10;

        // XOR
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0100;
        #10;

        // SLL
        a = 32'd3; b = 32'd2; alu_ctrl = 4'b0101;
        #10;

        // SRL
        a = 32'd16; b = 32'd2; alu_ctrl = 4'b0110;
        #10;

        // SRA (negative number)
        a = -32'sd16; b = 32'd2; alu_ctrl = 4'b0111;
        #10;

        // SLT: -1 < +1 (signed)
        a = -32'sd1; b = 32'd1; alu_ctrl = 4'b1000;
        #10;

        // SLTU: -1 < +1 (unsigned)
        a = -32'sd1; b = 32'd1; alu_ctrl = 4'b1001;
        #10;

        // Equal operands: SUB gives zero
        a = 32'd10; b = 32'd10; alu_ctrl = 4'b0001;
        #10;

        // Unsupported control code
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b1010;
        #10;

        $finish;
    end

endmodule
