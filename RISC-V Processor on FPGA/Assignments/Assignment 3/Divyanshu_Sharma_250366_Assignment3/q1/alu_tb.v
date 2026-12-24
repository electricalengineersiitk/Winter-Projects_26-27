module alu_tb;
    reg[31:0] a,b;
    reg[3:0]  alu_ctrl;
    wire[31:0] result;
    wire zero;
    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));
    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0,alu_tb);
        a=10;b=20;alu_ctrl=4'b0000;#10; //ADD
        a=50;b=20;alu_ctrl=4'b0001;#10; //SUB
        a=25;b=25;alu_ctrl=4'b0001;#10; //SUB equal 
        a=32'hF0F0F0F0;b=32'hFF00FF00;alu_ctrl =4'b0010;#10; //AND
        a=32'hF0F0F0F0;b=32'h0F0F0F0F; alu_ctrl =4'b0011;#10; //OR
        a=32'hAAAAAAAA;b=32'h55555555;alu_ctrl =4'b0100;#10; //XOR
        a=1;b=4; alu_ctrl=4'b0101;#10; //SLL
        a=32'h80000000;b=4; alu_ctrl= 4'b0110;#10; //SRL
        a=32'h80000000;b=4; alu_ctrl= 4'b0111;#10; //SRA
        a=32'hFFFFFFFF;b=1; alu_ctrl= 4'b1000;#10; //SLT
        a=32'hFFFFFFFF;b=1; alu_ctrl= 4'b1001;#10; //SLTU
        a=1;b=33;alu_ctrl=4'b0101;#10; //SLL
        a=5;b=7; alu_ctrl=4'b1111;#10;//result to 0

        $finish;
    end
    initial $monitor("t=%0t ctrl=%b a=%h b=%h result=%h zero=%b",$time, alu_ctrl, a, b, result, zero);
endmodule