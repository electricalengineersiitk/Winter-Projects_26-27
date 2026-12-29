module testbench;

// Inputs & Outputs:
reg [31:0] instr;
wire [31:0] imm;

immgen uut (instr, imm);

initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0,testbench);

        $monitor("instr = %b, imm = %b", instr, imm);   //
        // TEST CASES: (in the format shown below)
        // I-type: ADDI
        instr = 32'h00A00093; #10; // +10
        instr = 32'hFF600093; #10; // -10

        // I-type: LW
        instr = 32'h01412083; #10; // +20
        instr = 32'hFEC12083; #10; // -20

        // S-type: SW
        instr = 32'h00F12023; #10; // +15
        instr = 32'hFEF12823; #10; // -17

        // B-type: BEQ
        instr = 32'h00208463; #10; // +8
        instr = 32'hFE208CE3; #10; // -8

        // Unsupported opcode (R-type ADD)
        instr = 32'h003100B3; #10; // 0
        $display("Test Complete");

        $finish;
end

endmodule