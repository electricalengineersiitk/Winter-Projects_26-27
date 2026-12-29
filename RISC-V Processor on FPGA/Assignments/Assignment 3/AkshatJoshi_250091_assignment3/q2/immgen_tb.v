`timescale 1ns/1ps

module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        $monitor("t=%0t instr=%h op=%b -> imm=%h lsb=%b",
                 $time, instr, instr[6:0], imm, imm[0]);

        // I-type negative (-1)
        instr = 32'hFFF00013; #10;
        // S-type positive
        instr = 32'h02A02623; #10;
        // B-type branch (bit 0 = 0)
        instr = 32'hFE000EE3; #10;
        // U-type LUI
        instr = 32'h12345037; #10;
        // J-type JAL (bit 0 = 0)
        instr = 32'h0080006F; #10;
        // Default / unsupported
        instr = 32'h00000000; #10;

        $finish;
    end
endmodule
