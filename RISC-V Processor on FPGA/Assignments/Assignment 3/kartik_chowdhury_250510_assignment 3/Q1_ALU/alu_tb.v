`timescale 1ns/1ps

module alu_tb;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;

    wire [31:0] result;
    wire zero;

    // Instantiate ALU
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

        $display("Starting ALU Testbench");
        $display("---------------------------------------------");

        // ADD
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000;
        #10;
        $display("ADD: %d + %d = %d, zero=%b", a, b, result, zero);

        // SUB
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001;
        #10;
        $display("SUB: %d - %d = %d, zero=%b", a, b, result, zero);

        // AND
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0010;
        #10;
        $display("AND: %h", result);

        // OR
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0011;
        #10;
        $display("OR: %h", result);

        // XOR
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0100;
        #10;
        $display("XOR: %h", result);

        // SLL
        a = 32'd5; b = 32'd2; alu_ctrl = 4'b0101;
        #10;
        $display("SLL: %d", result);

        // SRL
        a = 32'h80000000; b = 32'd2; alu_ctrl = 4'b0110;
        #10;
        $display("SRL: %h", result);

        // SRA: negative number
        a = 32'h80000000; b = 32'd2; alu_ctrl = 4'b0111;
        #10;
        $display("SRA: %h", result);

        // SLT: -1 < +1 (signed)
        a = 32'hFFFFFFFF; b = 32'd1; alu_ctrl = 4'b1000;
        #10;
        $display("SLT (-1 < +1): %d", result);

        // SLTU: 0xFFFFFFFF < 1 (unsigned)
        a = 32'hFFFFFFFF; b = 32'd1; alu_ctrl = 4'b1001;
        #10;
        $display("SLTU (unsigned): %d", result);

        // Equal operands: SUB must give zero
        a = 32'd25; b = 32'd25; alu_ctrl = 4'b0001;
        #10;
        $display("Equal SUB: result=%d, zero=%b", result, zero);

        // Unsupported control code
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b1010;
        #10;
        $display("Unsupported: result=%h, zero=%b", result, zero);

        #10;
        $display("---------------------------------------------");
        $display("ALU Testbench Completed");

        $finish;

    end

endmodule