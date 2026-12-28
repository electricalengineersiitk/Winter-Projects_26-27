module sub(input [2:0] A,B, output reg [2:0] out);
    reg [2:0] w;
    always @(*) begin
        w= ~B+ 3'b001;
        out= A+w;
        
        end
endmodule