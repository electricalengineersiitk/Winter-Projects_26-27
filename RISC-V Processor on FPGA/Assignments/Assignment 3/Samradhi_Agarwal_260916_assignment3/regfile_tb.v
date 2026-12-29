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

    // 10ns clock period (rising edges at 5ns, 15ns, 25ns, ...)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Initialize inputs
        we = 0;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        waddr  = 5'd0;
        wdata  = 32'd0;

        // Display signal changes in terminal
        $monitor("t=%0t | clk=%b we=%b | waddr=x%0d wdata=0x%08h | raddr1=x%0d->0x%08h | raddr2=x%0d->0x%08h",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // Case 1: Verify initial state (x0 and other registers are 0)
        #3;
        raddr1 = 5'd0; raddr2 = 5'd5;
        #2; // posedge clk at t=5ns

        // Case 2: Write to x5 (check rising-edge behavior)
        #2; // t=7ns (between edges)
        we = 1; waddr = 5'd5; wdata = 32'hAAAA_BBBB;
        raddr1 = 5'd5; // Should still read 0 before posedge clk at t=15ns
        #3; // t=10ns (negedge clk) - should STILL be 0
        #6; // t=16ns (just after posedge clk at t=15ns) - should NOW be 0xAAAABBBB

        // Case 3: Write to x10 on next rising edge
        we = 1; waddr = 5'd10; wdata = 32'h1234_5678;
        #10; // t=26ns (after posedge clk at t=25ns)

        // Case 4: Verify BOTH combinational read ports simultaneously (no clock edge needed)
        we = 0;
        raddr1 = 5'd5;  // Should immediately read 0xAAAABBBB
        raddr2 = 5'd10; // Should immediately read 0x12345678
        #2; // t=28ns (no posedge occurred!)

        // Swap read addresses to verify both ports work independently
        raddr1 = 5'd10; // Immediately 0x12345678
        raddr2 = 5'd5;  // Immediately 0xAAAABBBB
        #2; // t=30ns

        // Case 5: Verify write enable (we = 0 should NOT overwrite x5)
        we = 0; waddr = 5'd5; wdata = 32'hDEAD_BEEF;
        #10; // t=40ns (passes posedge clk at t=35ns)
        // rdata2 (x5) should still be 0xAAAABBBB

        // Case 6: Attempt to write to x0 and verify it remains 0
        we = 1; waddr = 5'd0; wdata = 32'hFFFF_FFFF;
        raddr1 = 5'd0;
        #10; // t=50ns (passes posedge clk at t=45ns)
        // rdata1 (x0) must remain 0x00000000

        $finish;
    end
endmodule
