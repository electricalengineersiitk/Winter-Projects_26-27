`timescale 1ns/1ps

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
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

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        waddr  = 5'd0;
        wdata  = 32'd0;

        // write 0x11223344 to x3 (setup before posedge at t=15ns)
        #12;
        we = 1;
        waddr = 5'd3;
        wdata = 32'h1122_3344;
        #10; // t=22ns: x3 updated at t=15ns

        // write 0x55667788 to x7 (updates at posedge t=25ns)
        waddr = 5'd7;
        wdata = 32'h5566_7788;
        #10; // t=32ns

        // check combinational reads on both ports immediately (no clock edge needed)
        we = 0;
        raddr1 = 5'd3;
        raddr2 = 5'd7;
        #3;  // t=35ns (posedge happens here, but we=0)

        // verify write doesn't happen when we=0, and doesn't happen on falling edge
        waddr = 5'd3;
        wdata = 32'h9999_9999;
        #10; // crosses negedge at t=40ns and posedge at t=45ns -> x3 stays 0x11223344

        // swap read addresses combinationally
        raddr1 = 5'd7;
        raddr2 = 5'd3;
        #2;  // t=47ns

        // try writing to x0 with we=1 -> must stay 0
        we = 1;
        waddr = 5'd0;
        wdata = 32'hFFFF_FFFF;
        raddr1 = 5'd0;
        #10; // crosses posedge at t=55ns

        we = 0;
        #8;
        $finish;
    end
endmodule