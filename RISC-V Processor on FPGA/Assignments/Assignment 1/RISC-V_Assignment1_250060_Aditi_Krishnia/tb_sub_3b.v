module tb_sub_3b;
    reg  signed [2:0] a3, b3;
    wire signed [2:0] diff;
    wire              overflow;

    sub_3b uut (diff, overflow, a3, b3);

    initial begin
        $dumpfile("sub3.vcd");
        $dumpvars(0, tb_sub_3b);
        $monitor("%0t: A=%d (%b)  B=%d (%b)  |  A-B=%d (%b)  overflow=%b",
                 $time, a3, a3, b3, b3, diff, diff, overflow);

        
        a3 = 3'b011; b3 = 3'b001;  #5;     
        a3 = 3'b001; b3 = 3'b110;  #5;   
        a3 = 3'b010; b3 = 3'b101;  #5;   
     
        a3 = 3'b010; b3 = 3'b010;  #5;   
        a3 = 3'b100; b3 = 3'b100;  #5;   
        a3 = 3'b000; b3 = 3'b000;  #5;  
        // A < B
        a3 = 3'b001; b3 = 3'b011;  #5;   
        a3 = 3'b101; b3 = 3'b111;  #5;   
        a3 = 3'b100; b3 = 3'b001;  #5;   
        $finish;
    end
endmodule