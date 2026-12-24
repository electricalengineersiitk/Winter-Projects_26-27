`timescale 1ns/1ps
module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check;
        input [3:0] ctrl;
        input [31:0] x, y, expected;
        input expected_zero;
        begin
            alu_ctrl = ctrl; a = x; b = y; #10;
            if (result !== expected || zero !== expected_zero)
                $display("FAIL ctrl=%b a=%h b=%h result=%h zero=%b expected=%h/%b",
                         ctrl, x, y, result, zero, expected, expected_zero);
            else
                $display("PASS ctrl=%b result=%h zero=%b", ctrl, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        check(4'b0000, 32'd10, 32'd5, 32'd15, 1'b0);             // ADD
        check(4'b0001, 32'd10, 32'd5, 32'd5, 1'b0);              // SUB
        check(4'b0001, 32'd7, 32'd7, 32'd0, 1'b1);               // equal / zero
        check(4'b0010, 32'hF0F0, 32'h0FF0, 32'h00F0, 1'b0);      // AND
        check(4'b0011, 32'hF000, 32'h00F0, 32'hF0F0, 1'b0);      // OR
        check(4'b0100, 32'hAAAA, 32'h0FF0, 32'hA55A, 1'b0);      // XOR
        check(4'b0101, 32'd3, 32'd2, 32'd12, 1'b0);              // SLL
        check(4'b0101, 32'd3, 32'd34, 32'd12, 1'b0);             // shift uses b[4:0]
        check(4'b0110, 32'd32, 32'd2, 32'd8, 1'b0);              // SRL
        check(4'b0111, -32'sd16, 32'd2, -32'sd4, 1'b0);          // SRA
        check(4'b1000, -32'sd1, 32'd1, 32'd1, 1'b0);             // SLT signed
        check(4'b1001, -32'sd1, 32'd1, 32'd0, 1'b1);             // SLTU unsigned
        check(4'b1111, 32'd9, 32'd4, 32'd0, 1'b1);               // unsupported
        $finish;
    end
endmodule
