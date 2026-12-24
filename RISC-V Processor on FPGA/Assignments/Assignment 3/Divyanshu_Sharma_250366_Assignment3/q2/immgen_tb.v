module immgen_tb;
reg[31:0] instr;
wire[31:0] imm;
immgen dut(.instr(instr),.imm(imm));
initial begin
    $dumpfile("immgen.vcd");
    $dumpvars(0,immgen_tb);
    instr=32'h00A08293;#10;//ADDI x5,x1,10
    instr=32'hFFC08293;#10;//ADDI x5,x1,-4   
    instr=32'h0080A283;#10;//LW   x5,8(x1)   
    instr=32'hFF80A283;#10;//LW   x5,-8(x1)  
    instr=32'h0020A423;#10;//SW   x2,8(x1)   
    instr=32'hFE20AC23;#10;//SW   x2,-8(x1) 
    instr=32'h00208863;#10;//BEQ  x1,x2,+16 
    instr=32'hFE208CE3;#10;//BEQ  x1,x2,-8  
    instr=32'h123450B7;#10;//LUI others     
    $finish;
end
initial $monitor("t=%0t instr=%h imm=%h imm[0]=%b", $time, instr, imm, imm[0]);
endmodule
