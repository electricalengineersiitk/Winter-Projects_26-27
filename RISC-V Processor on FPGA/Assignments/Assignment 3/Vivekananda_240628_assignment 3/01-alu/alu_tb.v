`timescale 1ns/1ps

module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;
    integer control_code;
    integer case_number;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check;
        input [3:0] control;
        input [31:0] operand_a, operand_b, expected;
        begin
            alu_ctrl = control;
            a = operand_a;
            b = operand_b;
            case_number = case_number + 1;
            #10;
            if (result !== expected || zero !== (expected == 32'b0))
                $fatal(1, "ALU ctrl=%h a=%h b=%h: result=%h zero=%b, expected result=%h zero=%b",
                       alu_ctrl, a, b, result, zero, expected, (expected == 32'b0));
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(1, alu_tb);
        case_number = 0;

        check(4'h0, 32'd7,          32'd5,          32'd12);
        check(4'h0, 32'hffff_ffff,  32'd1,          32'd0);
        check(4'h1, 32'd12,         32'd5,          32'd7);
        check(4'h1, 32'd5,          32'd12,         32'hffff_fff9);
        check(4'h1, 32'd9,          32'd9,          32'd0);
        check(4'h2, 32'hf0f0_aa55,  32'h0ff0_550f,  32'h00f0_0005);
        check(4'h3, 32'hf0f0_aa55,  32'h0ff0_550f,  32'hfff0_ff5f);
        check(4'h4, 32'hf0f0_aa55,  32'h0ff0_550f,  32'hff00_ff5a);
        check(4'h5, 32'd3,          32'd33,         32'd6);
        check(4'h5, 32'd1,          32'd31,         32'h8000_0000);
        check(4'h6, 32'h8000_0000,  32'd33,         32'h4000_0000);
        check(4'h7, 32'h8000_0000,  32'd33,         32'hc000_0000);
        check(4'h7, 32'd8,          32'd32,         32'd8);
        check(4'h8, 32'hffff_ffff,  32'd1,          32'd1);
        check(4'h9, 32'hffff_ffff,  32'd1,          32'd0);
        check(4'h8, 32'd1,          32'hffff_ffff,  32'd0);
        check(4'h9, 32'd1,          32'hffff_ffff,  32'd1);

        for (control_code = 10; control_code < 16; control_code = control_code + 1)
            check(control_code[3:0], 32'd5, 32'd3, 32'd0);

        $display("PASS: %0d ALU checks", case_number);
        $finish;
    end
endmodule
