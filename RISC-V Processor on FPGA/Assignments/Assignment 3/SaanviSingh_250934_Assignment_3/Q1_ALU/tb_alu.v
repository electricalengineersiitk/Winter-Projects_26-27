module tb_alu;
reg[31:0] a,b;
reg[0:3] alu_ctrl;
wire [31:0] result;
wire zero_flag;

alu uut(a,b,alu_ctrl,result,zero_flag);
    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0,tb_alu);
        a={31'b0,1'b1};b={31'b0,1'b1};alu_ctrl=4'b0; #5;
        a={31'b0,1'b1};b={31'b0,1'b1};alu_ctrl=4'b0001; #5;
        a={31'b0,1'b1};b={30'b0,2'b11};alu_ctrl=4'b0001; #5;
        a=32'b0;b={31'b0,1'b1};alu_ctrl=4'b0010; #5;
        a={31'b0,1'b1};b={31'b0,1'b1};alu_ctrl=4'b0011; #5;
        a={31'b0,1'b1};b={31'b0,1'b1};alu_ctrl=4'b0100; #5;
        a={31'b0,1'b1};b={31'b0,1'b1};alu_ctrl=4'b0101; #5;
        a={31'b0,1'b1};b={31'b0,1'b1};alu_ctrl=4'b0110; #5;
        a={32{1'b1}};b={31'b0,1'b1};alu_ctrl=4'b0110; #5;
        a={30'b1,2'b0};b={31'b0,1'b1};alu_ctrl=4'b0111; #5;
        a={32{1'b1}};b={31'b0,1'b1};alu_ctrl=4'b0111; #5;
        
        a={31'b0,1'b1};b=32'b0;alu_ctrl=4'b1000; #5;
        a={32{1'b1}};b={31'b0,1'b1};alu_ctrl=4'b1000; #5;
        a={31'b0,1'b1};b=32'b0;alu_ctrl=4'b1001; #5;
        a={32{1'b1}};b={31'b0,1'b1};alu_ctrl=4'b1001; #5;
        a={{31'b0,1'b1}};b=32'b0;alu_ctrl=4'b1010; #5;
        $finish;
        end
endmodule
        


        
        
        
    