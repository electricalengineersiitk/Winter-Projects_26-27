// Immediate generator for ADDI/LW (I-type), SW (S-type), and BEQ (B-type).
module immgen (
    input  [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            7'b0010011, 7'b0000011: // I-type: ADDI, LW
                imm = {{20{instr[31]}}, instr[31:20]};
            7'b0100011: // S-type: SW
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            7'b1100011: // B-type: BEQ; bit 0 is the implicit zero
                imm = {{19{instr[31]}}, instr[31], instr[7],
                       instr[30:25], instr[11:8], 1'b0};
            default: imm = 32'd0;
        endcase
    end
endmodule
