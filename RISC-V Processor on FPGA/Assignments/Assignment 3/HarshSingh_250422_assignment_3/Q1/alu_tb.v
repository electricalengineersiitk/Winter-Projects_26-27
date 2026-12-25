`timescale 1ns/1ps

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    integer errors = 0;

    // Instantiate the Device Under Test (DUT)
    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    // Reusable task to apply inputs, wait, and self-check outputs
    task check;
        input [31:0] in_a;
        input [31:0] in_b;
        input [3:0]  ctrl;
        input [31:0] exp_res;
        input        exp_zero;
        input [127:0] label;
        begin
            a        = in_a;
            b        = in_b;
            alu_ctrl = ctrl;
            #10;
            if (result !== exp_res || zero !== exp_zero) begin
                $display("FAIL | %s | ctrl=%b a=%h b=%h | got res=%h zero=%b | exp res=%h zero=%b",
                         label, ctrl, in_a, in_b, result, zero, exp_res, exp_zero);
                errors = errors + 1;
            end else begin
                $display("PASS | %s | ctrl=%b a=%h b=%h | res=%h zero=%b",
                         label, ctrl, in_a, in_b, result, zero);
            end
        end
    endtask

    initial begin
        // Setup VCD dump for GTKWave
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        $display("---- Starting ALU Testbench ----");

        // Arithmetic
        check(32'd15,        32'd10,        4'b0000, 32'd25,        1'b0, "ADD basic");
        check(32'd25,        32'd10,        4'b0001, 32'd15,        1'b0, "SUB basic");
        check(32'h1234_5678, 32'h1234_5678, 4'b0001, 32'd0,         1'b1, "SUB equal/zero");

        // Bitwise logical
        check(32'hF0F0_AA55, 32'h0FF0_0F0F, 4'b0010, 32'h00F0_0A05, 1'b0, "AND");
        check(32'hF0F0_AA55, 32'h0FF0_0F0F, 4'b0011, 32'hFFF0_AF5F, 1'b0, "OR");
        check(32'hF0F0_AA55, 32'h0FF0_0F0F, 4'b0100, 32'hFF00_A55A, 1'b0, "XOR");

        // Shifts (including >31 shift amounts to verify b[4:0])
        check(32'h0000_0005, 32'd2,         4'b0101, 32'h0000_0014, 1'b0, "SLL basic");
        check(32'h0000_0001, 32'd33,        4'b0101, 32'h0000_0002, 1'b0, "SLL b[4:0]=1");
        check(32'h8000_0010, 32'd4,         4'b0110, 32'h0800_0001, 1'b0, "SRL basic");
        check(32'hF000_0000, 32'd36,        4'b0110, 32'h0F00_0000, 1'b0, "SRL b[4:0]=4");
        check(32'h8000_0010, 32'd4,         4'b0111, 32'hF800_0001, 1'b0, "SRA neg");
        check(32'hF000_0000, 32'd36,        4'b0111, 32'hFF00_0000, 1'b0, "SRA neg b[4:0]");
        check(32'h4000_0000, 32'd4,         4'b0111, 32'h0400_0000, 1'b0, "SRA pos");

        // Signed vs Unsigned comparison (-1 vs +1)
        check(32'hFFFF_FFFF, 32'h0000_0001, 4'b1000, 32'd1,         1'b0, "SLT -1 < +1");
        check(32'h0000_0001, 32'hFFFF_FFFF, 4'b1000, 32'd0,         1'b1, "SLT +1 < -1");
        check(32'hFFFF_FFFF, 32'h0000_0001, 4'b1001, 32'd0,         1'b1, "SLTU -1 < +1");
        check(32'h0000_0001, 32'hFFFF_FFFF, 4'b1001, 32'd1,         1'b0, "SLTU +1 < -1");

        // Unsupported control codes
        check(32'd123,       32'd456,       4'b1010, 32'd0,         1'b1, "UNSUP 1010");
        check(32'hFFFF_FFFF, 32'hFFFF_FFFF, 4'b1111, 32'd0,         1'b1, "UNSUP 1111");

        $display("---- Done: %0d error(s) ----", errors);
        $finish;
    end
endmodule
