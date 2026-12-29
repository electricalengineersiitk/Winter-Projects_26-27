module immgen (
    input  [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            // I-type (ADDI, LW): imm[11:0] = instr[31:20]
            7'b0010011, 7'b0000011:
                imm = {{20{instr[31]}}, instr[31:20]};

            // S-type (SW): imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            7'b0100011:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type (BEQ): imm[12|10:5|4:1|11], with bit 0 always 0
            7'b1100011:
                imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};

            // Any other opcode
            default:
                imm = 32'd0;
        endcase
    end
endmodule