module tb_sub3;
    reg signed [2:0] a3, b3;
    wire signed [2:0] sub3;
    wire overflow_flag;

    subtract test (a3,b3,sub3,overflow_flag);
    initial begin
        $dumpfile("sub_tb.vcd");
        $dumpvars(0,tb_sub3);

        a3 = 3'd3; b3 = 3'd2;   
        #5;

        a3 = 3'd2; b3 = 3'd3;   
        #5;

        a3 = -3'sd1; b3 = -3'sd1;   
        #5;

        a3 = -3'sd3; b3 = 3'sd1;   
        #5;

        a3 = 3'sd2; b3 = -3'sd1;   
        #5;

        a3 = -3'sd2; b3 = 3'sd3;   
        #5;
        
        a3 = 3'sd2; b3 = -3'sd4;   
        #5;


        $finish;
    end
endmodule
