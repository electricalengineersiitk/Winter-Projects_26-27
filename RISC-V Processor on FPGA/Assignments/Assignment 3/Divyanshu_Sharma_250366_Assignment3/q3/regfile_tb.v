module regfile_tb;
reg clk, we;
reg [4:0]raddr1, raddr2,waddr;
reg [31:0]wdata;
wire [31:0]rdata1,rdata2;
regfile dut (.clk(clk), .we(we),.raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),.wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));
initial clk = 0;
always #5 clk = ~clk;//rising edge after every 10 units
initial begin
    $dumpfile("regfile.vcd");
    $dumpvars(0, regfile_tb);
    we=0;waddr=1;wdata=32'hDEADBEEF;raddr1=1;raddr2=2;
    #10;
    we=1;waddr=1;wdata=32'h11111111;
    #10;
    waddr=2;wdata=32'h22222222;
    #10;
    raddr1=2;raddr2=1;
    #4;//any delay less than 5ns works
    waddr=0;wdata=32'hFFFFFFFF;raddr1=0;
    #10;
    we=0;waddr=1;wdata=32'h99999999;raddr1=1;
    #10;
    $finish;
end
initial $monitor("t=%0t clk=%b we=%b waddr=%0d wdata=%h | rdata1=%h rdata2=%h",$time, clk, we, waddr, wdata, rdata1, rdata2);
endmodule