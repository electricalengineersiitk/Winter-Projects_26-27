module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;

    immgen dut (.instr(instr), .imm(imm));

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        instr = 32'h06410093; #10;
        instr = 32'hFF80A283; #10;
        instr = 32'h00312A23; #10;
        instr = 32'hFE312623; #10;
        instr = 32'h00208863; #10;
        instr = 32'hFE2088E3; #10;
        $finish;
    end
endmodule
