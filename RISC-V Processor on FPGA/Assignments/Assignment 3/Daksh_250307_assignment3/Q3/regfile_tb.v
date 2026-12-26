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

        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

        #2  we = 1; waddr = 5'd5; wdata = 32'hAAAAAAAA;
            raddr1 = 5'd5; raddr2 = 5'd6;
        #10 waddr = 5'd6; wdata = 32'h55555555;
        #10 we = 0; waddr = 5'd5; wdata = 32'h12345678;
        #10 we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF;
            raddr1 = 5'd0;
        #10 we = 0; raddr1 = 5'd6; raddr2 = 5'd5;
        #10 $finish;
    end
endmodule
