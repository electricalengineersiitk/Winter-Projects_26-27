
module immgen (
    input  [31:0] instruction,
    output reg [31:0] imm
);

    always @(*) begin

        case (instruction[6:0])

            // I-type: ADDI and LW
            7'b0010011: begin
                if (instruction[14:12] == 3'b000)
                    imm = {{20{instruction[31]}}, instruction[31:20]};
                else
                    imm = 32'b0;
            end

            7'b0000011: begin
                if (instruction[14:12] == 3'b010)
                    imm = {{20{instruction[31]}}, instruction[31:20]};
                else
                    imm = 32'b0;
            end

            // S-type: SW
            7'b0100011: begin
                if (instruction[14:12] == 3'b010)
                    imm = {{20{instruction[31]}},
                           instruction[31:25],
                           instruction[11:7]};
                else
                    imm = 32'b0;
            end

            // B-type: BEQ
            7'b1100011: begin
                if (instruction[14:12] == 3'b000)
                    imm = {{19{instruction[31]}},
                           instruction[31],
                           instruction[7],
                           instruction[30:25],
                           instruction[11:8],
                           1'b0};
                else
                    imm = 32'b0;
            end

            // Unsupported opcode
            default: imm = 32'b0;

        endcase

    end

endmodule
