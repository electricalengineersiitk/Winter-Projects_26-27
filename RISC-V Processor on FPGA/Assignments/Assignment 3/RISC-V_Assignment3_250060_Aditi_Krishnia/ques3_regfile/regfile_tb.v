module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    
    initial clk = 0;
    always #5 clk = ~clk;
     initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
$monitor("%0t: clk=%b we=%b waddr=%0d wdata=%h | raddr1=%0d rdata1=%h | raddr2=%0d rdata2=%h",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);
        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

       
        @(negedge clk);                 
        we = 1; waddr = 5'd1; wdata = 32'hDEADBEEF; raddr1 = 5'd1;
       
        @(posedge clk); #1;                  
        @(negedge clk);                       
        we = 1; waddr = 5'd2; wdata = 32'h12345678;
        @(posedge clk); #1;                   
        we = 0; raddr1 = 5'd1; raddr2 = 5'd2; 

        @(negedge clk);                      
        raddr1 = 5'd2; raddr2 = 5'd1;         

        @(negedge clk);                     
        we = 0; waddr = 5'd1; wdata = 32'hFFFFFFFF; raddr1 = 5'd1;
        @(posedge clk); #1;                  

        @(negedge clk);                     
        we = 1; waddr = 5'd0; wdata = 32'hAAAAAAAA; raddr1 = 5'd0; raddr2 = 5'd0;
        @(posedge clk); #1;                  
        we = 0;

        #10 $finish;
    end
endmodule

    