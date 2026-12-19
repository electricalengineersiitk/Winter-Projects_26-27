module tb_sub;
     reg [2:0]A,B; wire [2:0]out;

    sub uut(A,B,out);
        initial begin 
            $dumpfile("sub.vcd");
            $dumpvars(0, tb_sub);
            A=3'b000; B=3'b000;
            #5;
            A=3'b001;B=3'b000;
            #5;
            A=3'b010; B= 3'b100;
            #5;
            end
endmodule