`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    integer pass_count;
    integer fail_count;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    task check;
        input [31:0]  in_instr;
        input [31:0]  exp_imm;
        input         check_lsb_zero;
        input [159:0] label;
        begin
            instr = in_instr;
            #10;
            if (imm === exp_imm && (!check_lsb_zero || imm[0] === 1'b0)) begin
                pass_count = pass_count + 1;
                $display("PASS | %0t | %-20s | instr=%h | op=%b | imm=%h (%0d) | lsb=%b",
                         $time, label, instr, instr[6:0], imm, $signed(imm), imm[0]);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL | %0t | %-20s | instr=%h | op=%b | imm=%h (exp %h) | lsb=%b",
                         $time, label, instr, instr[6:0], imm, exp_imm, imm[0]);
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        $timeformat(-9, 0, " ns", 6);

        pass_count = 0;
        fail_count = 0;

        // I-type: ADDI (opcode 0010011)
        check({12'h00A, 5'd1, 3'b000, 5'd5, 7'b0010011},
              32'h0000_000A, 1'b0, "I ADDI +10");
        check({12'hFFC, 5'd1, 3'b000, 5'd5, 7'b0010011},
              32'hFFFF_FFFC, 1'b0, "I ADDI -4");

        // I-type: LW (opcode 0000011)
        check({12'h008, 5'd1, 3'b010, 5'd5, 7'b0000011},
              32'h0000_0008, 1'b0, "I LW +8");
        check({12'hFF0, 5'd1, 3'b010, 5'd5, 7'b0000011},
              32'hFFFF_FFF0, 1'b0, "I LW -16");

        // S-type: SW (opcode 0100011)
        // +44 = 12'b0000001_01100
        check({7'b0000001, 5'd2, 5'd1, 3'b010, 5'b01100, 7'b0100011},
              32'h0000_002C, 1'b0, "S SW +44");
        // -12 = 12'hFF4 = 12'b1111111_10100
        check({7'b1111111, 5'd2, 5'd1, 3'b010, 5'b10100, 7'b0100011},
              32'hFFFF_FFF4, 1'b0, "S SW -12");

        // B-type: BEQ (opcode 1100011) - verify bit 0 is always 0
        // +16   = 13'b0_0_000000_1000_0  (imm[12]=0, imm[11]=0)
        check({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011},
              32'h0000_0010, 1'b1, "B BEQ +16");
        // +2060 = 13'b0_1_000000_0110_0  (imm[12]=0, imm[11]=1)
        check({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b0110, 1'b1, 7'b1100011},
              32'h0000_080C, 1'b1, "B BEQ +2060");
        // -8    = 13'b1_1_111111_1100_0  (imm[12]=1, imm[11]=1)
        check({1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011},
              32'hFFFF_FFF8, 1'b1, "B BEQ -8");
        // -2060 = 13'b1_0_111111_1010_0  (imm[12]=1, imm[11]=0)
        check({1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1010, 1'b0, 7'b1100011},
              32'hFFFF_F7F4, 1'b1, "B BEQ -2060");

        // Other opcodes should return 0
        // R-type ADD x3, x1, x2
        check({7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011},
              32'h0000_0000, 1'b0, "Other R-type ADD");
        // U-type LUI x5, 0x12345
        check({20'h12345, 5'd5, 7'b0110111},
              32'h0000_0000, 1'b0, "Other U-type LUI");
        // J-type JAL x1, offset
        check({20'h00008, 5'd1, 7'b1101111},
              32'h0000_0000, 1'b0, "Other J-type JAL");

        $display("Summary: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end
endmodule
