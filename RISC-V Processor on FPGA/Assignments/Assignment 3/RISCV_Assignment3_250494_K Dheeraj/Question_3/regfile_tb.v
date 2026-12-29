module regfile_tb;    
reg clk, we;    
reg [4:0] raddr1, raddr2, waddr;    
reg [31:0] wdata;    
wire [31:0] rdata1, rdata2;    
regfile dut (.clk(clk), .we(we), .raddr1(raddr1), 
.raddr2(raddr2), .waddr(waddr), .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2)); 

 initial begin
    clk = 0;
    forever #5 clk = ~clk;
end
initial begin
$dumpfile("regfile.vcd");
$dumpvars(0, regfile_tb);
    $monitor("Time=%0t clk=%b we=%b waddr=%d wdata=%d raddr1=%d rdata1=%d raddr2=%d rdata2=%d",
             $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);
    we = 0;
    waddr = 0;
    wdata = 0;
    raddr1 = 0;
    raddr2 = 0;

    #10;
    we = 1;
    waddr = 5;
    wdata = 100;

    #10;
    waddr = 10;
    wdata = 200;

    #10;
    waddr = 0;
    wdata = 500;

    #10;
    we = 0;
    raddr1 = 5;
    raddr2 = 10;

    #10;
    raddr1 = 0;
    raddr2 = 5;
    #10;
    $finish;
end
endmodule