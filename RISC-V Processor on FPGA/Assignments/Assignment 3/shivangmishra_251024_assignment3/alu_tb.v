
`timescale 1ns/1ps

module alu_tb;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;

    wire [31:0] result;
    wire zero;

    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    task check;
        input [3:0] ctrl;
        input [31:0] expected;

        begin
            alu_ctrl = ctrl;
            #10;

            if (result !== expected ||
                zero !== (expected == 32'b0)) begin

                $display("FAIL: ctrl=%b result=%h expected=%h zero=%b",
                         ctrl, result, expected, zero);

            end
            else begin

                $display("PASS: ctrl=%b result=%h zero=%b",
                         ctrl, result, zero);

            end
        end
    endtask

    initial begin

        $display("Starting ALU Testbench");

        // Test all ten operations
        a = 32'd15;
        b = 32'd3;

        check(4'b0000, 32'd18);   // ADD
        check(4'b0001, 32'd12);   // SUB
        check(4'b0010, 32'd3);    // AND
        check(4'b0011, 32'd15);   // OR
        check(4'b0100, 32'd12);   // XOR
        check(4'b0101, 32'd120);  // SLL
        check(4'b0110, 32'd1);    // SRL
        check(4'b0111, 32'd1);    // SRA
        check(4'b1000, 32'd0);    // SLT
        check(4'b1001, 32'd0);    // SLTU

        // Equal operands: SUB must produce zero
        a = 32'd25;
        b = 32'd25;
        check(4'b0001, 32'd0);

        // Negative operand: arithmetic right shift
        a = -32'sd16;
        b = 32'd2;
        check(4'b0111, 32'hFFFFFFFC);

        // Compare -1 with +1
        a = 32'hFFFFFFFF;
        b = 32'd1;

        check(4'b1000, 32'd1);    // SLT: -1 < +1
        check(4'b1001, 32'd0);    // SLTU: 4294967295 < 1 is false

        // Unsupported control code
        check(4'b1010, 32'd0);

        $display("ALU Testbench Completed");

        $finish;
    end

endmodule
