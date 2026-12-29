`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;

    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;

    wire [31:0] rdata1, rdata2;

    // Instantiate register file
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

    // Generate clock: 10 ns period
    always #5 clk = ~clk;

    initial begin

        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Initialize inputs
        clk = 0;
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        // TEST 1: Write 100 into x1
        #1;
        we = 1;
        waddr = 1;
        wdata = 100;
        raddr1 = 1;

        // Before rising edge, x1 should still be zero
        #3;
        if (rdata1 !== 32'd0)
            $display("FAIL: Write happened before rising edge");
        else
            $display("PASS: No write before rising edge");

        // After rising edge, x1 should contain 100
        #3;
        if (rdata1 !== 32'd100)
            $display("FAIL: x1 write failed");
        else
            $display("PASS: x1 = 100");

        // TEST 2: Write 200 into x2
        @(negedge clk);
        waddr = 2;
        wdata = 200;
        raddr2 = 2;
        we = 1;

        // Check before rising edge
        #1;
        if (rdata2 !== 32'd0)
            $display("FAIL: x2 changed before rising edge");
        else
            $display("PASS: x2 unchanged before rising edge");

        // Check after rising edge
        @(posedge clk);
        #1;
        if (rdata2 !== 32'd200)
            $display("FAIL: x2 write failed");
        else
            $display("PASS: x2 = 200");

        // TEST 3: Verify both combinational read ports
        we = 0;
        raddr1 = 1;
        raddr2 = 2;

        #1;
        if (rdata1 == 32'd100 && rdata2 == 32'd200)
            $display("PASS: Both read ports working");
        else
            $display("FAIL: Read port error");

        // TEST 4: Verify write enable
        @(negedge clk);
        we = 0;
        waddr = 3;
        wdata = 300;
        raddr1 = 3;

        @(posedge clk);
        #1;

        if (rdata1 !== 32'd0)
            $display("FAIL: Write enable not working");
        else
            $display("PASS: Write enable working");

        // TEST 5: Attempt to write into x0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 999;
        raddr1 = 0;

        @(posedge clk);
        #1;

        if (rdata1 !== 32'd0)
            $display("FAIL: x0 was modified");
        else
            $display("PASS: x0 remains zero");

        // TEST 6: Verify previous values are preserved
        we = 0;
        raddr1 = 1;
        raddr2 = 2;

        #1;
        if (rdata1 == 32'd100 && rdata2 == 32'd200)
            $display("PASS: Previous register values preserved");
        else
            $display("FAIL: Register values changed");

        #10;
        $display("Simulation completed");
        $finish;

    end

endmodule