`timescale 1ns/1ps

module immgen_tb;
    reg [31:0] instr;
    wire [31:0] imm;
    immgen dut (.instr(instr), .imm(imm));

    task check;
        input [31:0] instruction;
        input [31:0] expected;
        input [8*24-1:0] label;
        begin
            instr = instruction; #10;
            if (imm !== expected)
                $display("FAIL %-24s instr=%h got=%h expected=%h", label, instr, imm, expected);
            else
                $display("PASS %-24s instr=%h imm=%h (%0d)", label, instr, imm, $signed(imm));
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        // I-type positive +123 and negative -5; both ADDI and LW opcodes.
        check({12'd123, 5'd2, 3'b000, 5'd1, 7'b0010011}, 32'd123, "ADDI +123");
        check({12'hFFB, 5'd2, 3'b000, 5'd1, 7'b0010011}, 32'hFFFF_FFFB, "ADDI -5");
        check({12'd37, 5'd3, 3'b010, 5'd4, 7'b0000011}, 32'd37, "LW +37");
        check({12'hFE7, 5'd3, 3'b010, 5'd4, 7'b0000011}, 32'hFFFF_FFE7, "LW -25");

        // S-type immediate layout: imm[11:5] at [31:25], imm[4:0] at [11:7].
        check({7'd5, 5'd2, 5'd3, 3'b010, 5'd2, 7'b0100011}, 32'd162, "SW +162");
        check({7'h7D, 5'd2, 5'd3, 3'b010, 5'd27, 7'b0100011}, 32'hFFFF_FFBB, "SW -69");

        // B-type immediates are multiples of two; bit 0 must be zero.
        check({1'b0, 6'b000000, 1'b0, 5'd2, 5'd1, 3'b000, 4'b1010, 1'b0, 7'b1100011},
              32'd20, "BEQ +20");
        check({1'b1, 6'b111111, 1'b1, 5'd2, 5'd1, 3'b000, 4'b0110, 1'b1, 7'b1100011},
              32'hFFFF_FFEC, "BEQ -20");
        check(32'h0000_0000, 32'd0, "unsupported opcode");
        $finish;
    end
endmodule
