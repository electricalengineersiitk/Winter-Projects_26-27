// Q1: 32-bit Arithmetic Logic Unit (ALU).
module alu (
    input [31:0] a, b,       // Two 32-bit inputs.
    input [3:0] alu_ctrl,   // 4-bit control input.
    output reg [31:0] res,    // reg because assigned inside always.
    output zero       // 1 when res is 0.
);

    // Combinational circuit recalculates whenever an input changes.. no clock
    always @(*) begin
        case (alu_ctrl)
            4'b0000: res = a + b; // add: keep the lower 32 bits.
            4'b0001: res = a - b; // sub: two's complement subtraction.
            4'b0010: res = a & b; // AND
            4'b0011: res = a | b; // or
            4'b0100: res = a ^ b; // xor

            // RV32I allows shifts by 0 to 31, so 5 bits are sufficient to represent ..
            //hence only last 5 bits of b are used, i.e., b[4:0]

            4'b0101: res = a << b[4:0]; // SLL is shift left logical,
            //a<<b will shift all bits of a towards the left
            //by b positions. and the empty pos are filled with zeroes.
            
            4'b0110: res = a >> b[4:0]; // SRL: right shift logical, fill with zeroes

            // SRA preserves the sign of a negative number, so fills the empty 
            //positions with sign bit (msb) which is 1 for -ve nos.
            // $signed tells Verilog to interpret a as a signed number
            // >>> copies the sign bit into the new upper bits.
            
            4'b0111: res = $signed(a) >>> b[4:0];

            // SLT: compare a and b as SIGNED 32-bit integers.
            4'b1000: res = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;

            // SLTU: set less than unsigned..output is 0(a !<b ) or 1(if a<b unsigned)
            // Since a and b are declared unsigned, Verilog directly compares them as non-negative integers.

            4'b1001: res = (a < b) ? 32'd1 : 32'd0;

            default: res = 32'd0;
        endcase
    end

    // zero flag is 1 if the entire res is zero
    assign zero = (res == 32'd0);

endmodule




//if a = 11111000 (signed means: -(invert+1) =-(00000111) = -8). unsigned means 248
//and b=00000110 (signed means 5, unsigned also 5)
//then SLT a<b gives true and SLTU a<b gives false(res=0)
