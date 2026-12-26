`timescale 1ns / 1ps

module immgen_tb;

    reg  [31:0] instr;
    wire [31:0] imm;

    integer log_file;
    integer err_count;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    task automatic run_test (
        input [31:0] test_instr,
        input signed [31:0] exp_imm
    );
        begin
            instr = test_instr;
            #10;

            if (imm !== exp_imm) begin
                $display("FAIL | time=%0t | instr=%h | got=%0d (0x%h) | exp=%0d",
                         $time, instr, $signed(imm), imm, exp_imm);
                $fdisplay(log_file, "FAIL | time=%0t | instr=%h | got=%0d (0x%h) | exp=%0d",
                          $time, instr, $signed(imm), imm, exp_imm);
                err_count = err_count + 1;
            end else begin
                $display("PASS | time=%0t | instr=%h | imm=%0d (0x%h) | bit0=%b",
                         $time, instr, $signed(imm), imm, imm[0]);
                $fdisplay(log_file, "PASS | time=%0t | instr=%h | imm=%0d (0x%h) | bit0=%b",
                          $time, instr, $signed(imm), imm, imm[0]);
            end
        end
    endtask

    initial begin
        err_count = 0;

        // VCD waveform dump
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // Open log file
        log_file = $fopen("immgen.log", "w");
        if (log_file == 0) begin
            $display("Error opening log file");
            $finish;
        end

        $fdisplay(log_file, "--- Immediate Generator Simulation Log ---");

        // 1. I-type (ADDI: opcode = 0010011)
        run_test({12'd25, 5'd1, 3'b000, 5'd2, 7'b0010011}, 32'sd25);     // +25
        run_test({-12'sd12, 5'd1, 3'b000, 5'd2, 7'b0010011}, -32'sd12);   // -12

        // I-type (LW: opcode = 0000011)
        run_test({-12'sd4, 5'd2, 3'b010, 5'd3, 7'b0000011}, -32'sd4);     // -4

        // 2. S-type (SW: opcode = 0100011)
        run_test({7'b0000001, 5'd4, 5'd2, 3'b010, 5'b01000, 7'b0100011}, 32'sd40);   // +40
        run_test({7'b1111111, 5'd4, 5'd2, 3'b010, 5'b10000, 7'b0100011}, -32'sd16);  // -16

        // 3. B-type (BEQ: opcode = 1100011) - bit 0 must be 0
        run_test({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011}, 32'sd16);  // +16
        run_test({1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011}, -32'sd8);  // -8

        // Extra check for B-type bit 0
        if (imm[0] !== 1'b0) begin
            $display("FAIL | B-type bit 0 is not zero!");
            $fdisplay(log_file, "FAIL | B-type bit 0 is not zero!");
            err_count = err_count + 1;
        end

        // 4. Unsupported opcode (R-type: 0110011) -> expect 0
        run_test({7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}, 32'sd0);

        $fdisplay(log_file, "------------------------------------------");
        if (err_count == 0) begin
            $display("ALL TESTS PASSED");
            $fdisplay(log_file, "ALL TESTS PASSED");
        end else begin
            $display("TOTAL ERRORS: %0d", err_count);
            $fdisplay(log_file, "TOTAL ERRORS: %0d", err_count);
        end

        $fclose(log_file);
        $dumpflush;
        $finish;
    end

endmodule
