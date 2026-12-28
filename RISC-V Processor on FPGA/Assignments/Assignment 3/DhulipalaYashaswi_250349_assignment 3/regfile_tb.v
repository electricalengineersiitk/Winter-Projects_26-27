`timescale 1ns/1ps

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
        $dumpfile("regfile_tb.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

        @(negedge clk);
        we = 1; waddr = 5; wdata = 32'hAAAA5555; raddr1 = 5; raddr2 = 5;

        @(negedge clk);
        we = 1; waddr = 10; wdata = 32'h12345678; raddr1 = 5; raddr2 = 10;

        @(negedge clk);
        we = 0; waddr = 5; wdata = 32'hFFFFFFFF; raddr1 = 5; raddr2 = 10;

        @(negedge clk);
        we = 1; waddr = 0; wdata = 32'hFFFFFFFF; raddr1 = 0; raddr2 = 0;

        @(negedge clk);
        we = 0; raddr1 = 5; raddr2 = 10;

        #20;
        $finish;
    end
endmodule