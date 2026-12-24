`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (.clk(clk), .we(we), .raddr1(raddr1), .raddr2(raddr2),
                 .waddr(waddr), .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        #2;
        // Write register 5 on a rising edge.
        @(negedge clk); we = 1; waddr = 5; wdata = 32'h12345678;
        #1; raddr1 = 5; #1;
        if (rdata1 !== 32'd0) $display("FAIL: write occurred before rising edge");
        @(posedge clk); #1;
        if (rdata1 !== 32'h12345678) $display("FAIL: register 5 write/read");
        else $display("PASS: register 5 written on rising edge and read on port 1");

        // Write register 8; verify the second asynchronous read port too.
        @(negedge clk); waddr = 8; wdata = 32'hA5A5A5A5;
        @(posedge clk); #1; raddr2 = 8; #1;
        if (rdata2 !== 32'hA5A5A5A5) $display("FAIL: read port 2");
        else $display("PASS: combinational read port 2");

        // Disable write and confirm the old value remains unchanged.
        @(negedge clk); we = 0; waddr = 5; wdata = 32'hFFFFFFFF;
        @(posedge clk); #1; raddr1 = 5; #1;
        if (rdata1 !== 32'h12345678) $display("FAIL: write enable not respected");
        else $display("PASS: write enable respected");

        // Attempt to write x0; it must remain zero.
        @(negedge clk); we = 1; waddr = 0; wdata = 32'hFFFFFFFF;
        @(posedge clk); #1; raddr1 = 0; raddr2 = 0; #1;
        if (rdata1 !== 32'd0 || rdata2 !== 32'd0) $display("FAIL: x0 changed");
        else $display("PASS: x0 remains zero");

        $finish;
    end
endmodule
