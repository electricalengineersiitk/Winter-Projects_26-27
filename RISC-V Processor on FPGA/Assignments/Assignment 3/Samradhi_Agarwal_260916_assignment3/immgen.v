
module immgen (
    input [31:0] instr,
    output reg [31:0] imm
);

    always @(*) begin
        case (instr[6:0])

            7'b0010011, 7'b0000011: begin
                // I-type: ADDI, LW
                imm = {{20{instr[31]}}, instr[31:20]};
            end

            7'b0100011: begin
                // S-type: SW
                imm = {{20{instr[31]}},
                       instr[31:25], instr[11:7]};
            end

            7'b1100011: begin
                // B-type: BEQ
                imm = {{19{instr[31]}}, instr[31],
                       instr[7], instr[30:25],
                       instr[11:8], 1'b0};
            end

            default: begin
                imm = 32'b0;
            end

        endcase
    end

endmodule
