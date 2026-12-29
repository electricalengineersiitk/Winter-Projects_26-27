module alu (
 input [31:0] a, b,
 input [3:0] alu_ctrl,
 output reg [31:0] result,
 output zero
);
    always @(*) begin
        case (alu_ctrl)
        // TODO: Implement all ten operations
            4'b0000: result = a + b; // add
            4'b0001: result = a + (~b) + 1; // sub
            4'b0010: result = a & b; // and
            4'b0011: result = a | b; // or
            4'b0100: result = a ^ b; // xor
            4'b0101: result = a << b[4:0]; // sll
            4'b0110: result = a >> b[4:0]; // srl
            4'b0111: result = $signed(a) >>> b[4:0]; // sra
            4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // slt (signed)
            4'b1001: result = (a < b) ? 32'd1 : 32'd0; // sltu (unsigned)
        default: result = 32'b0;
        endcase
    end
 // TODO: Generate the zero flag
    assign zero = (result == 32'b0);
endmodule
