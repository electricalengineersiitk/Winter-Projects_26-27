`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (.instr(instr), .imm(imm));

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        instr = 32'h00A0_8293; #10; // ADDI (+10)
        instr = 32'hFFC0_8293; #10; // ADDI (-4)
        instr = 32'h0080_A283; #10; // LW (+8)
        instr = 32'h0020_A423; #10; // SW (+8)
        instr = 32'hFE20_AE23; #10; // SW (-4)
        instr = 32'h0020_8463; #10; // BEQ (+8, bit0=0)
        instr = 32'hFE20_8CE3; #10; // BEQ (-8, bit0=0)
        instr = 32'h0000_0033; #10; // R-type default -> 0

        $finish;
    end
endmodule
