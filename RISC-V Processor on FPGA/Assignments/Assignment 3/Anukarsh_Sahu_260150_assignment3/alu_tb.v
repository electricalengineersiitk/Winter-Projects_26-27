`timescale 1ns/1ps

module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check;
        input [3:0] ctrl;
        input [31:0] av, bv;
        input [31:0] expected;
        input expected_zero;
        begin
            alu_ctrl = ctrl; a = av; b = bv; #10;
            if (result !== expected || zero !== expected_zero)
                $display("FAIL ctrl=%b a=%h b=%h got=%h zero=%b expected=%h zero=%b",
                         ctrl, av, bv, result, zero, expected, expected_zero);
            else
                $display("PASS ctrl=%b a=%h b=%h result=%h zero=%b",
                         ctrl, av, bv, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        // All ten operations, including equal operands, negative SRA,
        // signed/unsigned -1 versus +1, and shift amount truncation to 5 bits.
        check(4'b0000, 32'd7, 32'd5, 32'd12, 1'b0);                 // ADD
        check(4'b0001, 32'd9, 32'd9, 32'd0, 1'b1);                  // SUB/equal
        check(4'b0010, 32'hF0F0_00FF, 32'h0FF0_F0F0, 32'h00F0_00F0, 1'b0);
        check(4'b0011, 32'hF000_0000, 32'h0000_00F0, 32'hF000_00F0, 1'b0);
        check(4'b0100, 32'hAAAA_5555, 32'hFFFF_0000, 32'h5555_5555, 1'b0);
        check(4'b0101, 32'd3, 32'd34, 32'd12, 1'b0);               // 34[4:0] = 2
        check(4'b0110, 32'h8000_0000, 32'd4, 32'h0800_0000, 1'b0);
        check(4'b0111, 32'h8000_0000, 32'd4, 32'hF800_0000, 1'b0);
        check(4'b1000, 32'hFFFF_FFFF, 32'd1, 32'd1, 1'b0);         // signed -1 < +1
        check(4'b1001, 32'hFFFF_FFFF, 32'd1, 32'd0, 1'b1);         // unsigned max > 1
        check(4'b1010, 32'h1234_5678, 32'h9ABC_DEF0, 32'd0, 1'b1); // unsupported
        $finish;
    end
endmodule
