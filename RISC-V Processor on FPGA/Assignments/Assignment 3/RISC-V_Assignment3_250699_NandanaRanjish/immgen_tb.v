module immgen_tb;
  reg [31:0] instr;
  wire [31:0] imm;
  immgen dut (.instr(instr), .imm(imm));

  task test(input [31:0] i, input [31:0] exp);
    begin
      instr = i; #10;
      if (imm === exp) $display("PASS instr=%h imm=%h", i, imm);
      else $display("FAIL instr=%h imm=%h (exp %h)", i, imm, exp);
      if (i[6:0] == 7'b1100011 && imm[0] !== 1'b0) $display("FAIL: B-type bit0 not zero");
    end
  endtask

  initial begin
    $dumpfile("immgen.vcd"); $dumpvars(0, immgen_tb);
    test(32'h00A08293, 32'd10);          // ADDI x5,x1,10
    test(32'hFFF08293, 32'hFFFFFFFF);    // ADDI x5,x1,-1
    test(32'h0080A283, 32'd8);           // LW x5,8(x1)
    test(32'hFF80A283, 32'hFFFFFFF8);    // LW x5,-8(x1)
    test(32'h0020A423, 32'd8);           // SW x2,8(x1)
    test(32'hFE20AC23, 32'hFFFFFFF8);    // SW x2,-8(x1)
    test(32'h00208463, 32'd8);           // BEQ x1,x2,+8
    test(32'hFE208CE3, 32'hFFFFFFF8);    // BEQ x1,x2,-8
    test(32'h002081B3, 32'd0);           // ADD (other opcode) -> 0
    $finish;
  end
endmodule