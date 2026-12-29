
module tb_subtracter;
reg [2:0]a;
reg [2:0]b;
wire [2:0]y;
wire c;
subtracter uut(a,b,y,c);
initial begin
    $dumpfile("generated.vcd");
     $monitor("%0t: a=%b b=%b | y=%b c=%b", $time, a, b, y,c);
     a=3'b000;b=3'b000;
     #10 a=3'b001;b=3'b011;  //a<b
     #10 a=3'b100;b=3'b011;  //a>b
     #10 a=3'b100;b=3'b100;  //a=b
      #10 $finish;
end

endmodule