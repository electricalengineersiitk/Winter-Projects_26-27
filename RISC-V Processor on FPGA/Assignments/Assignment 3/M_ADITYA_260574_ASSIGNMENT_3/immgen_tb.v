module immgen_tb;
  reg  [31:0] instr;
  wire [31:0] imm;

  immgen dut (.instr(instr), .imm(imm));

  task check(input [31:0] i, input [31:0] exp, input is_branch);
    begin
      instr = i;
      #10;
      if (imm !== exp)
        $display("FAIL instr=%h got=%h exp=%h", i, imm, exp);
      else
        $display("PASS instr=%h imm=%h", i, imm);
      if (is_branch && imm[0] !== 1'b0)
        $display("FAIL B-type bit0 is not zero");
    end
  endtask

  initial begin
    $dumpfile("immgen.vcd");
    $dumpvars(0, immgen_tb);

    check(32'h00500093, 32'h00000005, 0); // ADDI +5
    check(32'hFFF00093, 32'hFFFFFFFF, 0); // ADDI -1
    check(32'h0080A103, 32'h00000008, 0); // LW +8
    check(32'hFFC0A103, 32'hFFFFFFFC, 0); // LW -4
    check(32'h0020A423, 32'h00000008, 0); // SW +8
    check(32'hFE20AE23, 32'hFFFFFFFC, 0); // SW -4
    check(32'h00208463, 32'h00000008, 1); // BEQ +8
    check(32'hFE208CE3, 32'hFFFFFFF8, 1); // BEQ -8
    check(32'h002081E3, 32'h00000802, 1); // BEQ +2050
    check(32'h802080E3, 32'hFFFFF800, 1); // BEQ -2048
    check(32'h002081B3, 32'h00000000, 0); // R-type ADD -> 0

    $finish;
  end
endmodule