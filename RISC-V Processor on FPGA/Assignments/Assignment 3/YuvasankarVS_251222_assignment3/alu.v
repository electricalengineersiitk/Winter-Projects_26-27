module alu (
    input      [31:0] a, b,
    input      [3:0]  alu_ctrl,
    output reg [31:0] result,
    output            zero
);

    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a + b;                                // ADD
            4'b0001: result = a - b;                                // SUB
            4'b0010: result = a & b;                                // AND
            4'b0011: result = a | b;                                // OR
            4'b0100: result = a ^ b;                                // XOR
            4'b0101: result = a << b[4:0];                          // SLL (lower 5 bits)
            4'b0110: result = a >> b[4:0];                          // SRL (lower 5 bits)
            4'b0111: result = $signed(a) >>> b[4:0];                // SRA (lower 5 bits)
            4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT (signed)
            4'b1001: result = (a < b) ? 32'd1 : 32'd0;              // SLTU (unsigned)
            default: result = 32'd0;                                // Unsupported codes
        endcase
    end

    // Zero flag: 1 when result is zero
    assign zero = (result == 32'd0);

endmodule