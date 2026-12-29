`timescale 1ns/1ps

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (.clk(clk), .we(we), .raddr1(raddr1), .raddr2(raddr2),
                 .waddr(waddr), .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    always #5 clk = ~clk;

    initial begin
        clk = 0; we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Writes only happen at rising edges; reads update combinationally.
        #2; we = 1; waddr = 5'd5; wdata = 32'h1234_5678;
        raddr1 = 5'd5; raddr2 = 5'd5;
        #2; if (rdata1 !== 0) $display("FAIL: register changed before rising edge");
        #2; // Rising edge occurs at t=5 ns; check shortly after it.
        if (rdata1 !== 32'h1234_5678) $display("FAIL: register did not update on rising edge");
        #1;
        if (rdata1 !== 32'h1234_5678 || rdata2 !== 32'h1234_5678)
            $display("FAIL: both combinational read ports did not return x5");
        else $display("PASS: rising-edge write and both read ports");

        // With write enable low, x5 must keep its old value.
        @(negedge clk); we = 0; waddr = 5'd5; wdata = 32'hFFFF_FFFF;
        @(posedge clk); #1;
        if (rdata1 !== 32'h1234_5678) $display("FAIL: write occurred while we=0");
        else $display("PASS: write enable is respected");

        // Write attempt to x0 must leave x0 at zero.
        @(negedge clk); we = 1; waddr = 5'd0; wdata = 32'hDEAD_BEEF;
        @(posedge clk); raddr1 = 0; raddr2 = 5; #1;
        if (rdata1 !== 0) $display("FAIL: x0 did not remain zero");
        else $display("PASS: x0 remains zero");

        // Change read address away from a clock edge: outputs should respond immediately.
        raddr1 = 5; raddr2 = 0; #1;
        if (rdata1 !== 32'h1234_5678 || rdata2 !== 0)
            $display("FAIL: combinational read response");
        else $display("PASS: combinational reads respond to address changes");

        #10; $finish;
    end
endmodule
