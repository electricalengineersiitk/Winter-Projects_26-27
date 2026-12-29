`timescale 1ns/1ps
module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire zero;
    integer errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task check(input [31:0] A, B, input [3:0] C, input [31:0] exp_res, input [255:0] name);
        begin
            a = A; b = B; alu_ctrl = C;
            #10;
            if (result !== exp_res || zero !== (exp_res == 0)) begin
                $display("FAIL %-18s a=%h b=%h ctrl=%b -> res=%h zero=%b (exp %h)",
                         name, A, B, C, result, zero, exp_res);
                errors = errors + 1;
            end else
                $display("PASS %-18s a=%h b=%h ctrl=%b -> res=%h zero=%b",
                         name, A, B, C, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        check(32'd10,        32'd20,       4'b0000, 32'd30,        "ADD");
        check(32'hFFFFFFFF,  32'd1,        4'b0000, 32'd0,         "ADD overflow->0");
        check(32'd50,        32'd20,       4'b0001, 32'd30,        "SUB");
        check(32'd77,        32'd77,       4'b0001, 32'd0,         "SUB equal (zero)");
        check(32'hF0F0F0F0,  32'hFF00FF00, 4'b0010, 32'hF000F000,  "AND");
        check(32'hF0F0F0F0,  32'h0F0F0F0F, 4'b0011, 32'hFFFFFFFF,  "OR");
        check(32'hAAAAAAAA,  32'hFFFF0000, 4'b0100, 32'h5555AAAA,  "XOR");
        check(32'h00000001,  32'd4,        4'b0101, 32'h00000010,  "SLL");
        check(32'h00000001,  32'h00000025, 4'b0101, 32'h00000020,  "SLL (uses b[4:0]=5)");
        check(32'h80000000,  32'd4,        4'b0110, 32'h08000000,  "SRL");
        check(32'h80000000,  32'd4,        4'b0111, 32'hF8000000,  "SRA negative");
        check(32'hFFFFFF00,  32'd8,        4'b0111, 32'hFFFFFFFF,  "SRA negative 2");
        check(32'h40000000,  32'd4,        4'b0111, 32'h04000000,  "SRA positive");
        check(32'hFFFFFFFF,  32'd1,        4'b1000, 32'd1,         "SLT  -1 < +1");
        check(32'd1,         32'hFFFFFFFF, 4'b1000, 32'd0,         "SLT  +1 < -1");
        check(32'hFFFFFFFF,  32'd1,        4'b1001, 32'd0,         "SLTU 0xFFFFFFFF<1");
        check(32'd1,         32'hFFFFFFFF, 4'b1001, 32'd1,         "SLTU 1<0xFFFFFFFF");
        check(32'h12345678,  32'h9ABCDEF0, 4'b1010, 32'd0,         "Unsupported 1010");
        check(32'h12345678,  32'h9ABCDEF0, 4'b1111, 32'd0,         "Unsupported 1111");

        if (errors == 0) $display("ALL ALU TESTS PASSED");
        else             $display("%0d ALU TEST(S) FAILED", errors);
        $finish;
    end
endmodule
