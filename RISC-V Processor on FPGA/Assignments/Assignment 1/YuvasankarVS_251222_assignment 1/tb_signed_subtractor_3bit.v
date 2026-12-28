`timescale 1ns/1ps

module tb_signed_subtractor_3bit ;

    reg signed [2:0] A ; 
    reg signed [2:0] B ; 
    wire signed [3:0] Diff ;

    signed_subtractor_3bit uut (
        .A(A),
        .B(B),
        .Diff(Diff)
    );

    initial begin

        $dumpfile("subtractor_wave.vcd");
        $dumpvars(0, tb_signed_subtractor_3bit);

        $display("Time\tCondition\tA (dec/bin)\tB (dec/bin)\tDiff (dec/bin)");
        $display("-------------------------------------------------------------------------------------");
        $monitor("%0t\t%s\t\t%0d (%b)\t%0d (%b)\t%0d (%b)", 
                 $time, cond, A, A, B, B, Diff, Diff);
        //case1 
        cond = "A > B"; A = 3'sd3; B = 3'sd1 ; #10 ; 

        //case2
        cond = "A > B"; A = 3'sd3; B = -3'sd4 ; #10 ; 

        //case1 
        cond = "A = B"; A = 3'sd2; B = 3'sd2 ; #10 ; 

        //case2
        cond = "A = B"; A = -3'sd3; B = -3'sd3 ; #10 ; 

        //case1 
        cond = "A < B"; A = 3'sd1; B = 3'sd3 ; #10 ; 

        //case2
        cond = "A < B"; A = -3'sd4; B = 3'sd3 ; #10;

        $finish ; 

    end 

    reg [39:0] cond ;

endmodule