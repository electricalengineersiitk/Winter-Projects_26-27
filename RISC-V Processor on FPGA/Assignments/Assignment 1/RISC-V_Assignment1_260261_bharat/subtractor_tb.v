`timescale 1ns/1ns

module subtractor_tb;
    reg  [2:0] a, b;            
    wire [2:0] diff;            
    wire signed [2:0] a_s = a, b_s = b, diff_s = diff;

    
    subtractor uut (
        .a(a),
        .b(b),
        .diff(diff),
        .cout(cout),
        .overflow(overflow)
    );

    initial begin
        $dumpfile("subtractor.vcd");
        $dumpvars(0, subtractor_tb);

       $monitor("t=%0t | a=%0d (%b) b=%0d (%b) | diff=%0d (%b) cout=%b ovf=%b",
         $time, a_s, a, b_s, b, diff_s, diff, cout, overflow);

    
        a = 3'b011; b = 3'b001; 
        #10;
        a = 3'b111; b = 3'b101; 
        #10;

      
        a = 3'b010; b = 3'b010;
        #10;
        a = 3'b110; b = 3'b110; 
        #10;

        
        a = 3'b001; b = 3'b011; 
        #10;
        a = 3'b110; b = 3'b001; 
        #10;

        $finish;
    end
endmodule