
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

        // Generate waveform
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // Test ADD
        a = 32'd10; b = 32'd20; alu_ctrl = 4'b0000;
        #10;
        $display("ADD: result=%d, zero=%b", result, zero);

        // Test SUB
        a = 32'd20; b = 32'd10; alu_ctrl = 4'b0001;
        #10;
        $display("SUB: result=%d, zero=%b", result, zero);

        // Test AND
        a = 32'hF0F0; b = 32'h0FF0; alu_ctrl = 4'b0010;
        #10;
        $display("AND: result=%h, zero=%b", result, zero);

        // Test OR
        a = 32'hF000; b = 32'h00F0; alu_ctrl = 4'b0011;
        #10;
        $display("OR: result=%h, zero=%b", result, zero);

        // Test XOR
        a = 32'hAAAA; b = 32'hFFFF; alu_ctrl = 4'b0100;
        #10;
        $display("XOR: result=%h, zero=%b", result, zero);

        // Test SLL
        a = 32'd3; b = 32'd34; alu_ctrl = 4'b0101;
        #10;
        $display("SLL: result=%d, zero=%b", result, zero);

        // Test SRL
        a = 32'd32; b = 32'd2; alu_ctrl = 4'b0110;
        #10;
        $display("SRL: result=%d, zero=%b", result, zero);

        // Test SRA with negative operand
        a = -32'sd16; b = 32'd2; alu_ctrl = 4'b0111;
        #10;
        $display("SRA: result=%h, zero=%b", result, zero);

        // Test SLT: -1 < +1 (signed)
        a = -32'sd1; b = 32'd1; alu_ctrl = 4'b1000;
        #10;
        $display("SLT: result=%d, zero=%b", result, zero);

        // Test SLTU: -1 > +1 (unsigned)
        a = -32'sd1; b = 32'd1; alu_ctrl = 4'b1001;
        #10;
        $display("SLTU: result=%d, zero=%b", result, zero);

        // Test SUB with equal operands
        a = 32'd15; b = 32'd15; alu_ctrl = 4'b0001;
        #10;
        $display("SUB equal: result=%d, zero=%b", result, zero);

        // Test unsupported control code
        a = 32'd10; b = 32'd20; alu_ctrl = 4'b1010;
        #10;
        $display("Invalid: result=%d, zero=%b", result, zero);

        $finish;

    end

endmodule
