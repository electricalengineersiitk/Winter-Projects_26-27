`timescale 1ns/1ps

module immgen_tb;

reg [31:0] instr;
wire [31:0] imm;

immgen test (
    .instr(instr),
    .imm(imm)
);

//B type
task check;
input [31:0] in_instr;
input [31:0] exp_imm;
begin
    instr = in_instr;
#10
if (imm !== exp_imm) begin
                $display("FAIL");
            end

if(instr[6:0] == 7'b1100011 && imm[0] !== 1'b0) begin
    $display ("FAIL B type");
end
end
endtask

initial begin
    $dumpfile("immgen.vcd");
    $dumpvars(0, immgen_tb);

        // I type: ADDI
        check(32'h00A08293, 32'h0000000A);   
        check(32'hFFC08293, 32'hFFFFFFFC);   
        check(32'h7FF08293, 32'h000007FF);   
        check(32'h80008293, 32'hFFFFF800);    

        // I type: LW
        check(32'h0080A283, 32'h00000008);    
        check(32'hFF80A283, 32'hFFFFFFF8);    

        // S type: SW
        check(32'h0020A423, 32'h00000008);    
        check(32'hFE20AA23, 32'hFFFFFFF4);    
        check(32'h7E20AFA3, 32'h000007FF);    

        // B type: BEQ
        check(32'h00208863, 32'h00000010);   
        check(32'hFE208CE3, 32'hFFFFFFF8);   
        check(32'h002080E3, 32'h00000800);   
        check(32'h80208063, 32'hFFFFF000);   

        // Other opcodes return zero
        check(32'h002081B3, 32'h00000000);   
        check(32'h123452B7, 32'h00000000);   

end

endmodule