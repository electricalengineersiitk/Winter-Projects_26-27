`timescale 1ns / 1ps

module alu(
    input [3:0] alu_ctrl,
    input [31:0] a, b,
    output reg [31:0] result,
    output zero
);

always @(*) begin
    case (alu_ctrl)
        4'b0000: result = a + b;                                     // syntax is 4'b0000 , not 4'b"0000"
        4'b0001: result = a - b;
        4'b0010: result = a & b;
        4'b0011: result = a | b;
        4'b0100: result = a ^ b;
        4'b0101: result = a << b[4:0];                               // SLL
        4'b0110: result = a >> b[4:0];                               // SRL
        4'b0111: result = $signed(a) >>> b[4:0];                     // SRA (fixed: use lower 5 bits b[4:0])
        4'b1000: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT (signed)
        4'b1001: result = (a < b) ? 32'd1 : 32'd0;                   // SLTU (unsigned)
        default: result = 32'd0;                                     // note - here 32 bit to match bit properly
    endcase
end

assign zero = (result == 32'd0); // fixed: zero is 1 whenever result is 0

endmodule
