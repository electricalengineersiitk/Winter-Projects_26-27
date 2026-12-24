module immgen (
    input      [31:0] instr,
    output reg [31:0] imm, output reg [1:0]flag         //flag=0 means not B type, flag=1 means B type with LSB=0 and flag=2 means B type with LSB=1.
);
    always @(*) begin
        flag=0;
        case (instr[6:0])
            7'b0010011, 7'b0000011:  imm={{20{instr[31]}}, instr[31:20]};                                  // I-type
            7'b0100011:              imm={{20{instr[31]}},instr[31:25],instr[11:7]};                       // S-type
            7'b1100011:              begin 
                                        imm=  {{19{instr[31]}},instr[31],instr[7],instr[30:25], instr[11:8],1'b0};  // B-type
                                        flag=(imm[0])==0?1:2;
                                    end
                
            default:                 imm=32'b0;
        endcase
    end
endmodule