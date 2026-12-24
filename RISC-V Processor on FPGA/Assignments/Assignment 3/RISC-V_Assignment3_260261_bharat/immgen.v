module immgen (input [31:0]ins,output reg [31:0] imm);

always @(*)
begin

            case(ins[6:0])
            
            7'b0010011:  //I Type ADDI ke liye
            begin
            imm[31:0] = { {20{ins[31]}}, ins[31:20] };
            end
            
            7'b0000011:  //I Type LW ke liye
            begin
            imm[31:0] = { {20{ins[31]}}, ins[31:20] };
            end

            7'b0100011:  //S Type ke liye
            begin
            imm[4:0] = ins[11:7];
            imm[11:5] = ins[31:25];
            imm[31:12] = {20{ins[31]}};
            end
            
            7'b1100011:  //B Type ke liye
            begin
            imm = {{19{ins[31]}}, ins[31], ins[7], ins[30:25], ins[11:8], 1'b0};
            end

            default:
            imm = 32'd0;
            
            
            
            endcase

end

endmodule