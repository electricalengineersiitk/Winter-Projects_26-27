module tb_subtractor;
    reg [2:0] a3, b3;
    wire [2:0] diff3;
    wire cout;
    wire overflow;

    subtractor test (diff3, cout, overflow, a3, b3);

    initial begin
        $dumpfile("out.vcd");
        $dumpvars(0, tb_subtractor);

        // Case 1: A = B
        a3 = 3'b000; b3 = 3'b000;
        #5;
        a3 = 3'b011; b3 = 3'b011;
        #5;
        a3 = 3'b110; b3 = 3'b110;
        #5;

        // Case 2: A > B
        a3 = 3'b011; b3 = 3'b001;
        #5;
        a3 = 3'b001; b3 = 3'b110;
        #5;
        a3 = 3'b111; b3 = 3'b101;
        #5;

        // Case 3: A < B
        a3 = 3'b001; b3 = 3'b011;
        #5;
        a3 = 3'b110; b3 = 3'b001;
        #5;
        a3 = 3'b101; b3 = 3'b111;
        #5;

        $finish;
    end
endmodule