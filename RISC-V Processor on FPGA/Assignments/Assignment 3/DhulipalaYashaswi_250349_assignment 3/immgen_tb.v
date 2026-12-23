`timescale 1ns/1ps

module immgen_tb;
    reg [31:0] instr;
    wire [31:0] imm;

    immgen uut (.instr(instr), .imm(imm));

    initial begin
        $dumpfile("immgen_tb.vcd");
        $dumpvars(0, immgen_tb);

        instr = 32'h00500093; #10;
        instr = 32'hFFB00093; #10;
        instr = 32'h0080A103; #10;
        instr = 32'hFF80A103; #10;

        instr = 32'h0020A423; #10;
        instr = 32'hFE20AC23; #10;

        instr = 32'h00208463; #10;
        instr = 32'hFE208CE3; #10;
        instr = 32'h002080E3; #10;

        instr = 32'h00000033; #10;
        instr = 32'hFFFFFFFF; #10;

        $finish;
    end
endmodule