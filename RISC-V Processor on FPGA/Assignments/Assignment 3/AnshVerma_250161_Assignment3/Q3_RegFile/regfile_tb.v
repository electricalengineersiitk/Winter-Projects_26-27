
`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile uut (
        .clk(clk),
        .we(we),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        #2;

        // Check x0
        if (rdata1 == 0 && rdata2 == 0)
            $display("x0 check passed");
        else
            $display("x0 check failed");

        // Write to x5
        @(negedge clk);
        we = 1;
        waddr = 5;
        wdata = 32'h12345678;
        raddr1 = 5;

        #1;
        if (rdata1 == 0)
            $display("Write happens only on rising edge: passed");
        else
            $display("Write edge check failed");

        @(posedge clk);
        #1;

        if (rdata1 == 32'h12345678)
            $display("Write to x5 passed");
        else
            $display("Write to x5 failed");

        // Check combinational read
        raddr1 = 7;
        raddr2 = 5;
        #1;

        if (rdata1 == 0 && rdata2 == 32'h12345678)
            $display("Read ports passed");
        else
            $display("Read ports failed");

        // Write to x7
        @(negedge clk);
        waddr = 7;
        wdata = 32'hABCDEF12;
        raddr1 = 5;
        raddr2 = 7;

        @(posedge clk);
        #1;

        if (rdata1 == 32'h12345678 &&
            rdata2 == 32'hABCDEF12)
            $display("Both read ports passed");
        else
            $display("Both read ports failed");

        // Try writing with write enable disabled
        @(negedge clk);
        we = 0;
        waddr = 9;
        wdata = 32'hFFFFFFFF;
        raddr1 = 9;

        @(posedge clk);
        #1;

        if (rdata1 == 0)
            $display("Write enable check passed");
        else
            $display("Write enable check failed");

        // Try writing to x0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 32'hFFFFFFFF;
        raddr1 = 0;

        @(posedge clk);
        #1;

        if (rdata1 == 0)
            $display("Write to x0 check passed");
        else
            $display("Write to x0 check failed");

        $display("Testbench completed");
        $finish;
    end

endmodule