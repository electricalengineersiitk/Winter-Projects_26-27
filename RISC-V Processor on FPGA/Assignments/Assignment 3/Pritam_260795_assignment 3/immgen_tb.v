module immgen_tb;
    reg [31:0] instr;
    wire [31:0] imm;

    immgen dut(.instr(instr), .imm(imm));
    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        instr = 32'hFFC0_0013; #10;  //imm = -4
        instr = 32'h00A0_0013; #10;  //imm = +10
        instr = 32'h0080_2003; #10;  //imm = +8
        instr = 32'hFF80_2003; #10;  //imm = -8
        instr = 32'h0000_2423; #10;  //imm = +8
        instr = 32'hFE00_2E23; #10;  //imm = -4
        instr = 32'h0000_0863; #10;  //imm = +16
        instr = 32'hFE00_0EE3; #10;  //imm = -4
        instr = 32'h0000_0033; #10;  //imm = 0
        $finish;
    end
endmodule