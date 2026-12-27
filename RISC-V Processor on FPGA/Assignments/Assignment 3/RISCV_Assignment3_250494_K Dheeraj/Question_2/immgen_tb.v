module immgen_tb;
reg[31:0] instr;
wire[31:0] imm;
immgen uut(.instr(instr),.imm(imm));
initial begin 
$dumpfile("immgen.vcd");
$dumpvars(0, immgen_tb);
    $monitor ("Time = %0t,Instruction = %b,Immediate = %b,Bit0 = %b",$time,instr,imm,imm[0]);
    instr=32'b00110001001000100000000100010011;#10; //postive I
    instr=32'b10110001001000100000000100010011;#10; //Negative I
    instr=32'b00011000001010000000000110000011;#10;
    instr=32'b10011000001010000000000110000011;#10; //negatiive I
    instr=32'b01000011110111110010000100100011;#10;
    instr=32'b11000011110111110010000100100011;#10; //negative S
    instr=32'b11000100100101000000011011100011;#10;
    instr=32'b01000100100101000000011011100011;#10;

    instr=32'b00110010101000101100010111010101;#10; //unsupported case
    $finish;

end
endmodule