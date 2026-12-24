module alu(input [31:0] a, b, input [3:0] alu_ctrl, output reg [31:0] result, output reg zero_flag);
    always @(*)
        begin
        if(alu_ctrl==4'b0)  result= a+b;
        else if(alu_ctrl==4'b0001)  result=  a-b;
        else if(alu_ctrl==4'b0010)  result=  a&b;
        else if(alu_ctrl==4'b0011)  result=  a|b;
        else if(alu_ctrl==4'b0100)  result=  a^b;
        else if(alu_ctrl==4'b0101)  result=  a<<b[4:0];
        else if(alu_ctrl==4'b0110)  result=  a>>b[4:0];
        else if(alu_ctrl==4'b0111)  result=  $signed(a)>>>b[4:0];
        else if(alu_ctrl==4'b1000)
            begin
                if(-a<-b) result=1;
                else result=0;
            end
        else if(alu_ctrl==4'b1001) result= a<b?1:0;
        else result=4'b0;
        if(result==4'b0) zero_flag=1'b1;
        else zero_flag=1'b0;
        end
    endmodule