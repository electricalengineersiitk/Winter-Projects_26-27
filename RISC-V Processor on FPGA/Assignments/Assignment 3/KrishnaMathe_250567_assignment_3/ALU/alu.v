module alu (
 input [31:0] a, b,
 input [3:0] alu_ctrl,
 output reg [31:0] result,
 output zero
);
 always @(*) begin
 case (alu_ctrl)
 // TODO: Implement all ten operations
	4'b0000: result = a+b;
	4'b0001: result = $signed(a)-$signed(b); // Verify
	4'b0010: result = a&b;
	4'b0011: result = a|b;
	4'b0100: result = a^b;
	4'b0101: result = a<<b[4:0]; // SLL = Shift Left Logical
	4'b0110: result = a>>b[4:0]; // SRL = Shift Right Logical
	4'b0111: result = $signed(a)>>>b[4:0]; // SRA = Shift Right Arithmetic
	4'b1000: result = ($signed(a)<$signed(b)) ? 1 : 0;// SLT (signed) = Set Less Than
	4'b1001: result = (a<b) ? 1 : 0;//SLTU (unsigned) = Set Less Than Unsigned
	default: result = 32'b0;
 endcase
 end
 assign zero = (result == 32'b0) ? 1 : 0;
endmodule
