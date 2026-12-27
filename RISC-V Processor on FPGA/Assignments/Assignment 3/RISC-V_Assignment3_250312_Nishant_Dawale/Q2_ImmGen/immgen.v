`timescale 1ns/1ps

// Immediate generator for the RV32I subset
//
// Picks the immediate bits out of the instruction according to its format
// and sign-extends them (instr[31] is always the sign bit) to 32 bits.
//
//   I-type (ADDI 0010011, LW 0000011): imm[11:0]  = instr[31:20]
//   S-type (SW   0100011):             imm[11:5]  = instr[31:25]
//                                      imm[4:0]   = instr[11:7]
//   B-type (BEQ  1100011):             imm[12]    = instr[31]
//                                      imm[11]    = instr[7]
//                                      imm[10:5]  = instr[30:25]
//                                      imm[4:1]   = instr[11:8]
//                                      imm[0]     = 0 (branch targets are 2-byte aligned)
//   any other opcode:                  imm = 0

module immgen (
    input      [31:0] instr,
    output reg [31:0] imm
);
    always @(*) begin
        case (instr[6:0])
            7'b0010011, 7'b0000011:                                        // I-type
                imm = {{20{instr[31]}}, instr[31:20]};
            7'b0100011:                                                    // S-type
                imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            7'b1100011:                                                    // B-type
                imm = {{19{instr[31]}}, instr[31], instr[7],
                       instr[30:25], instr[11:8], 1'b0};
            default:
                imm = 32'd0;
        endcase
    end
endmodule
