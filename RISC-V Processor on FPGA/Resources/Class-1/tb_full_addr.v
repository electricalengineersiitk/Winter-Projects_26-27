module tb_full_addr;
    reg [3:0] a4, b4;
    wire [3:0] sum4;
    wire carry;

    full_addr_4b test (sum4, carry, a4, b4);
    initial begin
        $dumpfile("op.vcd");
        $dumpvars(0,tb_full_addr);
        a4 = 4'b0000; b4 = 4'b0000;   
        #5;
        a4 = 4'b0001; b4 = 4'b0001; 
        #5;
        a4 = 4'b0011; b4 = 4'b0101;  
        #5;
        a4 = 4'b0111; b4 = 4'b0001;   
        #5;
        a4 = 4'b1000; b4 = 4'b1000;   
        #5;
        a4 = 4'b1010; b4 = 4'b0101;   
        #5;
        a4 = 4'b1111; b4 = 4'b0001;
        #5;
        a4 = 4'b1111; b4 = 4'b1111;   
        #5;
        $finish;
    end
endmodule
