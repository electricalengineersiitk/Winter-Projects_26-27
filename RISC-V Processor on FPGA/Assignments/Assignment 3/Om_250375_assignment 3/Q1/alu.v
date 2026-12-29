module alu (
 input [31:0] a, b,
 input [3:0] alu_ctrl,            
 output reg [31:0] result,
 output zero
);
    always @(*) begin
        case (alu_ctrl)
        4'b0000 : result = a + b ;                      //ADDITION
        4'b0001 : result = a - b ;                      //SUBTRACTION
        4'b0010 : result = a & b ;                      //AND
        4'b0011 : result = a | b ;                      //OR          
        4'b0100 : result = a ^ b ;                      //XOR
        4'b0101 : result = a << b[4:0] ;                //SLL
        4'b0110 : result = a >> b[4:0] ;                //SRL
        4'b0111 : result = $signed(a) >>> b[4:0] ;      //SRA
        4'b1000 : result = $signed(a) < $signed(b) ;    //SLT
        4'b1001 : result = (a < b) ? 32'd1 : 32'd0 ;    //SLTU
        // TODO: Implement all ten operations
        default: result = 32'b0;
        endcase
    end
assign zero = (result == 0);
 // TODO: Generate the zero flag
endmodule
