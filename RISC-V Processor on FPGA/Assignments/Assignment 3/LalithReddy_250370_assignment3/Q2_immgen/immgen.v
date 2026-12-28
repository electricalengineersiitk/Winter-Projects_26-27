// Immediate generator: builds the 32-bit immediate from the instruction,
// using the opcode to pick the format (field layouts from class).
module immgen (
    input  [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            // I-type (ADDI = 0010011, LW = 0000011): instr[31:20], sign-extended
            7'b0010011, 7'b0000011:
                imm = {{20{instr[31]}}, instr[31:20]};
            // S-type (SW = 0100011): instr[31:25] and instr[11:7], sign-extended
            7'b0100011:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            // B-type (BEQ = 1100011): instr[31], instr[7], instr[30:25], instr[11:8], 0
            // that is a 13-bit value, so 19 copies of the sign bit go in front
            7'b1100011:
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            default:
                imm = 32'b0;                            // any other opcode -> 0
        endcase
    end
endmodule
