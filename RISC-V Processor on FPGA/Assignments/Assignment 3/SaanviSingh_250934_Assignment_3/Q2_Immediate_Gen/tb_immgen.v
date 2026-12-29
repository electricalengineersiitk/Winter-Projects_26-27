module tb_immgen;
reg[31:0] instr; wire[31:0] imm; wire [1:0]flag;

immgen uut(instr,imm,flag);
    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, tb_immgen);
        instr= {{11{1'b0}},1'b1,{13{1'bx}},7'b0010011}; #5;
        instr= {12'hFFF,{13{1'bx}},7'b0010011}; #5;
        instr={{7{1'b0}},13'bxxxx,5'b00001,7'b0100011}; #5;
        instr={{7{1'b1}},13'bxxxx,5'b11111,7'b0100011}; #5;
        instr={{7{1'b0}},{13{1'bx}},5'b00010,7'b1100011}; #5;
        instr={{7{1'b1}},{13{1'bx}},5'b11111,7'b1100011}; #5;
        instr={{25{1'bx}},7'b0110011}; #5;

        $finish;
        end
        
endmodule

