// Q2: Immediate generator for the I, S and B type immediates
module immgen (
    input [31:0] instr,  // given 32-bit instruction.
    output reg [31:0] imm // Extracted 32-bit immediate.
);

    // The lowest 7 bits are the opcode (opcode identifies the format)
    // This is combinational logic-
    always @(*) begin
        case (instr[6:0])

            // I-type (ADDI and LW): the 12-bit immediate is instr[31:20].
            // instr[31] is the sign bit.
            // {20{instr[31]}} replicates it 20 times.
            // Total width = 20 + 12 = 32.
            7'b0010011, 7'b0000011:   imm = {{20{instr[31]}}, instr[31:20]};

            // S-type (SW): the 12-bit immediate is split into two fields:
            // imm[11:5] = instr[31:25] (7 bits)
            // imm[4:0]  = instr[11:7]  (5 bits)
            7'b0100011:  imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // B-type (BEQ): the branch offset is a 13-bit signed value.
            // imm[12]   = instr[31]    (sign)
            // imm[11]   = instr[7]
            // imm[10:5] = instr[30:25]
            // imm[4:1]  = instr[11:8]
            // imm[0]    = 0            (branch offsets are multiples of 2)
            // The 13-bit value needs 19 extra sign bits.
            // Total width = 19 + 1 + 1 + 6 + 4 + 1 = 32.
            7'b1100011:
                imm = {{19{instr[31]}}, instr[31], instr[7],
                       instr[30:25], instr[11:8], 1'b0};

            // All other opcodes (including R-type) return zero.
            default: imm = 32'd0;
        endcase
    end
endmodule
