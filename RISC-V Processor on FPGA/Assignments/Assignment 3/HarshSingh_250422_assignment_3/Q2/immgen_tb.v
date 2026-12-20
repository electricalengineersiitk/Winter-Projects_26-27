`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    integer errors = 0;

    // Instantiate the Device Under Test (DUT)
    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    // Reusable task to apply instruction, wait, and verify generated immediate
    task check;
        input [31:0]  in_instr;
        input [31:0]  exp_imm;
        input         is_btype;
        input [127:0] label;
        begin
            instr = in_instr;
            #10;
            if (imm !== exp_imm || (is_btype && imm[0] !== 1'b0)) begin
                $display("FAIL | %s | instr=%h | got imm=%h (bit0=%b) | exp imm=%h",
                         label, in_instr, imm, imm[0], exp_imm);
                errors = errors + 1;
            end else begin
                $display("PASS | %s | instr=%h | imm=%h (dec=%0d, bit0=%b)",
                         label, in_instr, imm, $signed(imm), imm[0]);
            end
        end
    endtask

    initial begin
        // Setup VCD dump for GTKWave
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        $display("---- Starting Immediate Generator Testbench ----");

        // I-type: ADDI (opcode 0010011)
        check({12'h00A, 5'd2, 3'b000, 5'd1, 7'b0010011},
              32'h0000_000A, 1'b0, "ADDI +10");
        check({12'hFF0, 5'd2, 3'b000, 5'd1, 7'b0010011},
              32'hFFFF_FFF0, 1'b0, "ADDI -16");

        // I-type: LW (opcode 0000011)
        check({12'h018, 5'd4, 3'b010, 5'd3, 7'b0000011},
              32'h0000_0018, 1'b0, "LW +24");
        check({12'hFFC, 5'd4, 3'b010, 5'd3, 7'b0000011},
              32'hFFFF_FFFC, 1'b0, "LW -4");

        // S-type: SW (opcode 0100011)
        // +40 = 12'b0000001_01000
        check({7'b0000001, 5'd5, 5'd6, 3'b010, 5'b01000, 7'b0100011},
              32'h0000_0028, 1'b0, "SW +40");
        // -12 = 12'b1111111_10100
        check({7'b1111111, 5'd5, 5'd6, 3'b010, 5'b10100, 7'b0100011},
              32'hFFFF_FFF4, 1'b0, "SW -12");

        // B-type: BEQ (opcode 1100011) - verifies imm[0] == 0 and scrambled bit order
        // +16   = 13'b0_0_000000_1000_0
        check({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b1000, 1'b0, 7'b1100011},
              32'h0000_0010, 1'b1, "BEQ +16");
        // +2062 = 13'b0_1_000000_0111_0 (exercises imm[11] = instr[7] = 1)
        check({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b0111, 1'b1, 7'b1100011},
              32'h0000_080E, 1'b1, "BEQ +2062");
        // -8    = 13'b1_1_111111_1100_0
        check({1'b1, 6'b111111, 5'd2, 5'd1, 3'b000, 4'b1100, 1'b1, 7'b1100011},
              32'hFFFF_FFF8, 1'b1, "BEQ -8");

        // Unsupported opcodes -> must return 0
        // R-type: ADD (opcode 0110011)
        check({7'b0000000, 5'd3, 5'd2, 3'b000, 5'd1, 7'b0110011},
              32'h0000_0000, 1'b0, "R-type ADD");
        // U-type: LUI (opcode 0110111)
        check({20'h12345, 5'd1, 7'b0110111},
              32'h0000_0000, 1'b0, "U-type LUI");

        $display("---- Done: %0d error(s) ----", errors);
        $finish;
    end
endmodule
