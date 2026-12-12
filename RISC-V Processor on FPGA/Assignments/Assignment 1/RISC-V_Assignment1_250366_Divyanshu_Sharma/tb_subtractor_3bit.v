module tb_subtractor_3bit;
reg signed[2:0] A,B;
wire signed[3:0] diff;
subtractor_3bit uut(A,B,diff);
initial begin
    $dumpfile("generated.vcd");
    $dumpvars(0,tb_subtractor_3bit);
    $monitor("%0t: a=%0d b=%0d diff=%0d",$time,A,B,diff);
    // A = B 
        A =  3'sd0; B =  3'sd0; #10; 
        A = -3'sd2; B = -3'sd2; #10; 
        A =  3'sd3; B =  3'sd3; #10; 

    // A > B 
        A =  3'sd3; B =  3'sd1; #10; 
        A =  3'sd2; B = -3'sd3; #10; 
        A =  3'sd3; B = -3'sd4; #10;
        A = -3'sd1; B = -3'sd3; #10; 

    // A < B  
        A =  3'sd1; B =  3'sd3; #10; 
        A = -3'sd2; B =  3'sd2; #10; 
        A = -3'sd4; B =  3'sd3; #10; 
        A = -3'sd3; B = -3'sd1; #10; 
        A = -3'sd1; B =  3'sd2; #10; 
        $finish;
end

endmodule