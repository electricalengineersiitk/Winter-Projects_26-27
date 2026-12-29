module immgen (
    input  [31:0] instr,
    output reg [31:0] imm
);

    always @(*) begin
        case (instr[6:0])
            // I-type (ADDI: 0010011, LW: 0000011)
            7'b0010011, 7'b0000011:
                imm = {{20{instr[31]}}, instr[31:20]};

            // S-type (SW: 0100011)
            7'b0100011:
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type (BEQ: 1100011) - bit 0 is always 0
            7'b1100011:
                imm = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};

            // Other opcodes
            default:
                imm = 32'd0;
        endcase
    end

endmodule
