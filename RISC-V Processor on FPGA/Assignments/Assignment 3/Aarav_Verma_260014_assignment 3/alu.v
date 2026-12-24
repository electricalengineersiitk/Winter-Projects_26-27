module alu(
    input [31:0] a, b,
    input [3:0] alu_ctrl,
    output reg [31:0] res,
    output zero);

    always @(*)
        case(alu_ctrl)
            4'b0000: res = a + b;
            4'b0001: res = a - b;
            4'b0010: res = a & b;
            4'b0011: res = a | b;
            4'b0100: res = a ^ b;
            4'b0101: res = a << b[4:0];
            4'b0110: res = a >> b[4:0];
            4'b0111: res = $signed(a) >>> b[4:0];
            4'b1000: res = $signed(a) < $signed(b);
            4'b1001: res = a < b;
            default: res = 32'b0;
        endcase
    
    assign zero = res == 32'b0;
endmodule