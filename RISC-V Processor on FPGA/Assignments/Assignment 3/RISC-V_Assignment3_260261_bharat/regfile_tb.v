`timescale 1ns/1ns

module regfile_tb;
    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (
        .clk(clk),
        .we(we),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        $monitor("t=%0t | clk=%b we=%b | waddr=x%0d wdata=%h | r1=x%0d->%h r2=x%0d->%h",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

       
        clk = 0; we = 1; waddr = 5'd5; wdata = 32'hAAAA1111;
        raddr1 = 5'd5; raddr2 = 5'd0;
        #3; 

        @(posedge clk); #1; 

       
        #2; 
        wdata = 32'hBBBB2222;
        #4; 

        @(posedge clk); #1; 

        
        #2; 
        we = 0; waddr = 5'd5; wdata = 32'h99999999;

        @(posedge clk); #1; 

        #2; 
        we = 1; waddr = 5'd10; wdata = 32'h12345678;

        @(posedge clk); #1; 
        
        #2; 
        we = 0; raddr1 = 5'd10; raddr2 = 5'd5;
        #1; 

        #2; 
        we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF; raddr1 = 5'd0;

        @(posedge clk); #1; 
        #4; 
        $finish;
    end
endmodule
