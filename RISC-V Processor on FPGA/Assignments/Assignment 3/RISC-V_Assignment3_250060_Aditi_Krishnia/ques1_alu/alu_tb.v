 module alu_tb;
 reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer pass = 0, fail = 0;

    alu dut (.a(a),.b(b),.alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    
   initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        $monitor("%0t: alu_ctrl=%b a=%h b=%h | result=%h zero=%b", $time, alu_ctrl, a, b, result, zero);

        
        alu_ctrl = 4'b0000; a = 32'd10; b = 32'd5;  #10;  
        alu_ctrl = 4'b0001; a = 32'd20;b = 32'd7; #10;  
        alu_ctrl = 4'b0001; a = 32'd25; b = 32'd25;  #10;   
        alu_ctrl = 4'b0010; a = 32'hF0F0F0F0; b = 32'h0FF00FF0; #10;  
        alu_ctrl = 4'b0011; a = 32'hF0F0F0F0; b = 32'h0FF00FF0; #10; 
        alu_ctrl = 4'b0100; a = 32'hF0F0F0F0; b = 32'h0FF00FF0; #10; 
        alu_ctrl = 4'b0101; a = 32'd1; b = 32'd4; #10; 
        alu_ctrl = 4'b0101; a = 32'd1; b = 32'd36; #10;  
        alu_ctrl = 4'b0110; a = 32'h80000000; b = 32'd4;#10; 
        alu_ctrl = 4'b0111; a = 32'hFFFFFFF0; b = 32'd2; #10; 
        alu_ctrl = 4'b1000; a = 32'hFFFFFFFF; b = 32'd1; #10; 
        alu_ctrl = 4'b1001; a = 32'hFFFFFFFF; b = 32'd1; #10; 

        
        alu_ctrl = 4'b1010; a = 32'd123; b = 32'd456; #10;  

        $finish;
    end
endmodule
