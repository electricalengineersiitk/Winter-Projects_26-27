module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    

    immgen dut (.instr(instr), .imm(imm));
    wire signed [31:0] imm_signed = imm;
    wire               imm_bit0   = imm[0];
   initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        $monitor("%0t: instr=%h | imm=%h (%0d) imm[0]=%b", $time, instr, imm, imm_signed, imm_bit0);
        
        instr = 32'h00A08293; #10;   
        instr = 32'hFF40A283; #10; 
        
        instr = 32'h0020A423; #10;  
        instr = 32'hFE20AC23; #10; 
        
        instr = 32'h00208863; #10; 
        instr = 32'hFE208CE3; #10; 
        
        instr = 32'h002081B3; #10;  

        $finish;
    end
endmodule