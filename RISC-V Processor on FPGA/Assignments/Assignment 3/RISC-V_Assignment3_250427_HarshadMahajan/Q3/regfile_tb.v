
`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;

    wire [31:0] rdata1, rdata2;

    regfile regf (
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
        clk = 0;
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        // 1. Test writing only on rising edge
        @(negedge clk);
        we = 1;
        waddr = 5;
        wdata = 32'h12345678;

        #1;
        if (rdata1 == 0)
            $display("PASS: No write before rising edge");

        @(posedge clk);
        #1;
        raddr1 = 5;
        #1;

        if (rdata1 == 32'h12345678)
            $display("PASS: Write occurs on rising edge");

        // 2. Test both combinational read ports
        raddr1 = 5;
        raddr2 = 5;
        #1;

        if (rdata1 == 32'h12345678 &&
            rdata2 == 32'h12345678)
            $display("PASS: Both read ports work");

        // 3. Test write enable
        @(negedge clk);
        we = 0;
        waddr = 6;
        wdata = 32'hABCDEF12;

        @(posedge clk);
        #1;
        raddr1 = 6;
        #1;

        if (rdata1 == 0)
            $display("PASS: Write enable works");

        // 4. Attempt write to x0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        raddr1 = 0;
        raddr2 = 0;
        #1;

        if (rdata1 == 0 && rdata2 == 0)
            $display("PASS: x0 remains zero");

        $display("Testing completed");
        $finish;
    end

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
    end

endmodule
