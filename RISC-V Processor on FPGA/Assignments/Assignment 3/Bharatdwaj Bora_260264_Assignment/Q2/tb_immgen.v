`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer checks;

    immgen dut (.instr(instr), .imm(imm));

    task check;
        input [31:0] instruction;
        input [31:0] expected;
        input [160*8-1:0] label;
        begin
            instr = instruction;
            #1;
            checks = checks + 1;
            if (imm !== expected) begin
                $display("FAIL %0s: instr=%h imm=%h (expected %h)", label, instruction, imm, expected);
                $fatal(1);
            end
            if (instruction[6:0] == 7'b1100011 && imm[0] !== 1'b0) begin
                $display("FAIL %0s: B-type immediate bit 0 is not zero", label);
                $fatal(1);
            end
            $display("PASS %0s: imm=%h", label, imm);
        end
    endtask

    task check_i;
        input [11:0] value;
        input [6:0] opcode;
        input [160*8-1:0] label;
        reg [31:0] instruction;
        begin
            instruction = {value, 5'd2, 3'b000, 5'd1, opcode};
            check(instruction, {{20{value[11]}}, value}, label);
        end
    endtask

    task check_s;
        input [11:0] value;
        input [160*8-1:0] label;
        reg [31:0] instruction;
        begin
            instruction = {value[11:5], 5'd2, 5'd1, 3'b010, value[4:0], 7'b0100011};
            check(instruction, {{20{value[11]}}, value}, label);
        end
    endtask

    task check_b;
        input integer offset;
        input [160*8-1:0] label;
        reg [31:0] instruction;
        reg [12:0] value;
        begin
            value = offset[12:0];
            instruction = {value[12], value[10:5], 5'd3, 5'd2, 3'b000,
                           value[4:1], value[11], 7'b1100011};
            check(instruction, {{19{value[12]}}, value[12], value[11], value[10:5], value[4:1], 1'b0}, label);
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        checks = 0;
        instr = 0;

        check_i(12'h123, 7'b0010011, "ADDI positive I immediate");
        check_i(12'hf80, 7'b0010011, "ADDI negative I immediate");
        check_i(12'h064, 7'b0000011, "LW positive I immediate");
        check_i(12'hfa0, 7'b0000011, "LW negative I immediate");
        check_s(12'h456, "SW positive S immediate");
        check_s(12'hf90, "SW negative S immediate");
        check_b(14, "BEQ positive B immediate");
        check_b(-14, "BEQ negative B immediate");
        check({7'b0000000, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}, 32'b0, "unsupported opcode");

        $display("Immediate generator testbench passed %0d checks.", checks);
        $finish;
    end
endmodule
