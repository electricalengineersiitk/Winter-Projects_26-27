`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Author Name - Sujay Kandalkar
// Create Date: 11.12.2026 23:23:27
// Design Name: 
// Module Name: three_bit_signed_subtractor_testbench
// Target Devices: 
//////////////////////////////////////////////////////////////////////////////////
//////////////////////////////////////////////////////////////////////////////////

module tb_three_signed_subtractor;
reg signed [2:0] a,b;
wire signed [2:0] diff;
wire c_out, overflow;

three_bit_signed_subtractor dut(.a(a), .b(b), .diff(diff), .c_out(c_out), .overflow(overflow));

initial begin


        // Prints values automatically every time inputs change
        $monitor("Time=%0t | A=%b (%0d) | B=%b (%0d) | Diff=%b (%0d) | Overflow=%b",
                 $time, a, a, b, b, diff, diff, overflow);

        // Case 1: A > B
        a = 3'b011; b = 3'b001; // +3 - (+1) = +2 (010)
        #5;
        a = 3'b010; b = 3'b111; // +2 - (-1) = +3 (011)
        #5;

        // Case 2: A = B
        a = 3'b010; b = 3'b010; // +2 - (+2) =  0 (000)
        #5;
        a = 3'b101; b = 3'b101; // -3 - (-3) =  0 (000)
        #5;

        // Case 3: A < B
        a = 3'b001; b = 3'b011; // +1 - (+3) = -2 (110)
        #5;
        a = 3'b101; b = 3'b111; // -3 - (-1) = -2 (110)
        #5;

   
        a = 3'b011; b = 3'b110; // +3 - (-2) = +5 (Out of range -> Overflow = 1)
        #5;

        $finish;
    end

endmodule
