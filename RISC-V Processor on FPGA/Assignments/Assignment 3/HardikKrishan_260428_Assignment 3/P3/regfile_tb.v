`timescale 1ns/1ps
module regfile_tb;
reg clk , we ;
reg [4:0]  raddr1, raddr2, waddr;
reg [31:0] wdata;
wire [31:0] rdata1, rdata2;

regfile uut ( .clk(clk) , .we(we), .raddr1(raddr1), .raddr2(raddr2),.waddr(waddr), .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2) );

initial clk=0;
always #5 clk= ~clk;

initial begin 
    $dumpfile("regfile.vcd");
    $dumpvars(0,regfile_tb);
    $monitor("t=%0t | clk=%b we=%b | waddr=x%0d wdata=%h | r1=x%0d(%h) r2=x%0d(%h)",
         $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);
    
    clk=0 ; we=0; raddr1= 5'b0 ; raddr2 = 5'b0 ; waddr=5'b0; wdata=32'b0;
    #2;

    we = 1; waddr = 5'd1; wdata = 32'h0000_00AA;
    @(posedge clk);
    #1;
    we=0 ; waddr= 5'd2; wdata= 32'h0000_00BB;
    @(posedge clk);
    #1;
    we=0 ; raddr1 = 5'd1 ; raddr2=5'd2 ;
    #5
    we = 1; waddr = 5'd0; wdata = 32'hDEAD_BEEF;
    @(posedge clk); #1;
    we = 0; raddr1 = 5'd0;
    #5;
    we = 0; waddr = 5'd1; wdata = 32'hFFFF_FFFF;
    @(posedge clk); #1;
    raddr1 = 5'd1;
    #5;

    $finish;
    end

endmodule 


