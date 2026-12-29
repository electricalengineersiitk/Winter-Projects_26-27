module alu_tb;
reg[31:0] a,b;
reg[3:0] alu_ctrl;
wire[31:0] result;
wire zero;
alu uut(.a(a),.b(b),.alu_ctrl(alu_ctrl),.result(result),.zero(zero));
initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, alu_tb);
    $monitor ("Time = %0t,Ctrl = %b,A = %b,B = %b,Result = %b,zero=%b",$time,alu_ctrl,a,b,result,zero);
    a=32'd10;b=32'd8;alu_ctrl=4'b0000;#10;  //add
    a=32'd18;b=32'd10;alu_ctrl=4'b0001;#10; //sub
    a=32'd10;b=32'd10;alu_ctrl=4'b0001;#10; //equal operand
    a=32'd10;b=32'd8;alu_ctrl=4'b0010;#10;  //and
    a=32'd10;b=32'd8;alu_ctrl=4'b0011;#10;  //or
    a=32'd10;b=32'd8;alu_ctrl=4'b0100;#10;  //xor
    a=32'd7;b=32'd2;alu_ctrl=4'b0101;#10;   //sll
    a=32'd7;b=32'd2;alu_ctrl=4'b0110;#10;   //srl
    a=32'd9;b=32'd2;alu_ctrl=4'b0111;#10;    //sra
    a=-32'd9;b=32'd2;alu_ctrl=4'b0111;#10;    //sra negative operand
    a=32'hFFFFFFFF;b=32'd1;alu_ctrl=4'b1000;#10;    //slt
    a=32'hFFFFFFFF;b=32'd1;alu_ctrl=4'b1001;#10;    //sltu
    a=32'd10;b=32'd100;alu_ctrl=4'b1010;#10;    //default
    $finish;
end

endmodule