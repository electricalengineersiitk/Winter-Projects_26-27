`timescale 1ns / 1ps
module tb_alu(); // no input output ports for testbench

    reg [3:0] alu_ctrl;
    reg [31:0] a;
    reg [31:0] b;
    wire zero;
    wire [31:0] result; // error here - difference in result [31:0] (32-entry array memory) and [31:0] result (32-bit bus)
    integer errors = 0;
    integer log_file;

    alu dut(.alu_ctrl(alu_ctrl), .a(a), .b(b), .zero(zero), .result(result)); // .() based port mapping

    // Attempt - self checking testbench
    task automatic check (
        input [3:0]  t_ctrl,
        input [31:0] t_a,
        input [31:0] t_b,
        input        expected_zero,
        input [31:0] expected_result
    ); // new thread memory for every task call; input keywords and widths are required
        begin
            alu_ctrl = t_ctrl;
            a        = t_a; // fixed: drive a and b with task inputs t_a and t_b
            b        = t_b;
            #10;
            // using !== instead of != to safe check all 4 states (0, 1, X, Z)
            if (result !== expected_result || zero !== expected_zero) begin
                // $display("format string with % placeholders", arg1, arg2, ..., arg8);
                $display("[FAIL] %0t ns | ctrl=%b | a=0x%08h | b=0x%08h | got=0x%08h (z=%b), exp=0x%08h (z=%b)",
                         $time, t_ctrl, t_a, t_b, result, zero, expected_result, expected_zero);
                $fdisplay(log_file, "[FAIL] %0t ns | ctrl=%b | a=0x%08h | b=0x%08h | got=0x%08h (z=%b), exp=0x%08h (z=%b)",
                          $time, t_ctrl, t_a, t_b, result, zero, expected_result, expected_zero);
                errors = errors + 1;
            end
            else begin
                $display("[PASS] %0t ns | ctrl=%b | a=0x%08h | b=0x%08h | res=0x%08h | zero=%b",
                         $time, t_ctrl, t_a, t_b, result, zero);
                $fdisplay(log_file, "[PASS] %0t ns | ctrl=%b | a=0x%08h | b=0x%08h | res=0x%08h | zero=%b",
                          $time, t_ctrl, t_a, t_b, result, zero);
            end
        end
    endtask

    initial begin
        $dumpfile("alu_simulation.vcd"); // value change dump
        $dumpvars(0, tb_alu);            // (hierarchy levels: 0 means all, <module_name>)

        log_file = $fopen("alu_simulation.log", "w");
        if (log_file == 0) begin
            $display("ERROR: Failed to open alu_simulation.log");
            $finish;
        end

        $fdisplay(log_file, "=== ALU Simulation Log ===");

        // All 10 operations + required edge cases (note argument order: ctrl, a, b, exp_zero, exp_result)
        check(4'b0000, 32'd10,        32'd5,         1'b0, 32'd15);        // ADD
        check(4'b0001, 32'd10,        32'd5,         1'b0, 32'd5);         // SUB
        check(4'b0010, 32'hFF00_FF00, 32'h0F0F_0F0F, 1'b0, 32'h0F00_0F00); // AND
        check(4'b0011, 32'hFF00_FF00, 32'h0F0F_0F0F, 1'b0, 32'hFF0F_FF0F); // OR
        check(4'b0100, 32'hAAAA_AAAA, 32'h5555_5555, 1'b0, 32'hFFFF_FFFF); // XOR
        check(4'b0101, 32'h0000_0001, 32'd4,         1'b0, 32'h0000_0010); // SLL
        check(4'b0110, 32'h8000_0000, 32'd4,         1'b0, 32'h0800_0000); // SRL
        check(4'b0111, 32'h8000_0000, 32'd4,         1'b0, 32'hF800_0000); // SRA (negative operand)
        check(4'b0101, 32'h0000_0001, 32'd36,        1'b0, 32'h0000_0010); // SLL (lower 5 bits: 36 -> 4)
        check(4'b0001, 32'd42,        32'd42,        1'b1, 32'd0);         // SUB (equal operands -> zero=1)
        check(4'b1000, -32'd1,        32'd1,         1'b0, 32'd1);         // SLT  (-1 < +1 -> 1)
        check(4'b1001, -32'd1,        32'd1,         1'b1, 32'd0);         // SLTU (-1 < +1 -> 0)
        check(4'b1010, 32'h1234_5678, 32'h8765_4321, 1'b1, 32'd0);         // Unsupported opcode -> 0, zero=1
        check(4'b1111, 32'hFFFF_FFFF, 32'hFFFF_FFFF, 1'b1, 32'd0);         // Unsupported opcode -> 0, zero=1

        $fdisplay(log_file, "==========================");
        if (errors == 0) begin
            $display("PASS: All 14 test cases passed!");
            $fdisplay(log_file, "PASS: All 14 test cases passed!");
        end else begin
            $display("FAIL: %0d errors found.", errors);
            $fdisplay(log_file, "FAIL: %0d errors found.", errors);
        end

        $fclose(log_file);
        $dumpflush;
        $finish;
    end
endmodule
