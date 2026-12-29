module tb_3bitsignedsubtractor;
    reg [2:0] a3, b3;
    wire cout;
    wire [2:0] diff;
    wire overflow;

    subtractor_3b_twos_comp test (diff, cout,overflow, a3, b3);
    initial begin
        $dumpfile("subtractor_3b.vcd");
        $dumpvars(0,tb_3bitsignedsubtractor);
        a3 = 3'b000; b3 = 3'b000;
        #5;
        a3 = 3'b101; b3 = 3'b101;
        #5;
        a3 = 3'b011; b3 = 3'b001;
        #5;
        a3 = 3'b001; b3 = 3'b110;
        #5;
        a3 = 3'b001; b3 = 3'b011;
        #5;
        a3 = 3'b110; b3 = 3'b001;
        #5;
        a3 = 3'b011; b3 = 3'b110;
        #5;
        a3 = 3'b100; b3 = 3'b001;
        #5;
        $finish;
    end
endmodule
