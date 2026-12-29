`timescale 1ns / 1ps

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

    // 10ns clock period (rising edge every 10ns starting at 5ns)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        $display("Time\tclk\twe\twaddr\twdata\t\traddr1\trdata1\t\traddr2\trdata2");
        $monitor("%0t\t%b\t%b\t%0d\t%h\t%0d\t%h\t%0d\t%h",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // Initialize signals
        we = 0; waddr = 5'd0; wdata = 32'd0; raddr1 = 5'd0; raddr2 = 5'd0;
        #2;

        // 1. Attempt to write to x0 (we=1) and verify it remains 0 after rising edge
        we = 1; waddr = 5'd0; wdata = 32'hDEAD_BEEF;
        #10;
        we = 0; raddr1 = 5'd0; raddr2 = 5'd0;
        #5;

        // 2. Write to x1 with we=1 (should update ONLY on the rising edge of clk)
        we = 1; waddr = 5'd1; wdata = 32'h1111_2222;
        raddr1 = 5'd1; // Check before rising edge: should still be 0
        #2;
        #8;            // After rising edge: x1 should now be 0x11112222

        // 3. Write to x2 with we=1
        waddr = 5'd2; wdata = 32'h3333_4444;
        #10;

        // 4. Attempt write to x3 with we=0 (should NOT write)
        we = 0; waddr = 5'd3; wdata = 32'hAAAA_BBBB;
        raddr1 = 5'd3;
        #10;

        // 5. Verify both combinational read ports simultaneously (x1 and x2)
        raddr1 = 5'd1; raddr2 = 5'd2;
        #10;

        // Change read addresses without waiting for a clock edge
        raddr1 = 5'd2; raddr2 = 5'd0;
        #5;

        $finish;
    end
endmodule