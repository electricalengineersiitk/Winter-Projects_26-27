`timescale 1ns/1ps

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

    // 10ns clock period (rising edge every 5ns, 15ns, 25ns, ...)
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

        $display("Time | clk | we | waddr |   wdata    | r1 |   rdata1   | r2 |   rdata2   | Case");
        $display("--------------------------------------------------------------------------------------");

        // 1. Write to x1 on rising edge
        @(negedge clk);
        we = 1; waddr = 5'd1; wdata = 32'hAAAA_1111;
        raddr1 = 5'd1; raddr2 = 5'd0;
        #1; // Check before rising edge: should NOT have written yet
        $display("%4t |  %b  | %b  |  x%02d  | 0x%h | x%02d| 0x%h | x%02d| 0x%h | Before posedge (x1 unchanged)",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        @(posedge clk); #1; // After rising edge: x1 should now be updated
        $display("%4t |  %b  | %b  |  x%02d  | 0x%h | x%02d| 0x%h | x%02d| 0x%h | After posedge (x1 written)",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // 2. Write to x2 on rising edge and verify both read ports simultaneously
        @(negedge clk);
        we = 1; waddr = 5'd2; wdata = 32'hBBBB_2222;
        @(posedge clk); #1;
        raddr1 = 5'd1; raddr2 = 5'd2; #1; // Combinational read check
        $display("%4t |  %b  | %b  |  x%02d  | 0x%h | x%02d| 0x%h | x%02d| 0x%h | Both read ports (x1, x2)",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // 3. Test combinational read (change read addresses without waiting for clock)
        raddr1 = 5'd2; raddr2 = 5'd1; #1;
        $display("%4t |  %b  | %b  |  x%02d  | 0x%h | x%02d| 0x%h | x%02d| 0x%h | Combinational read swap",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // 4. Test write enable = 0 (should NOT overwrite x1)
        @(negedge clk);
        we = 0; waddr = 5'd1; wdata = 32'hDEAD_BEEF;
        @(posedge clk); #1;
        raddr1 = 5'd1; #1;
        $display("%4t |  %b  | %b  |  x%02d  | 0x%h | x%02d| 0x%h | x%02d| 0x%h | WE=0 (x1 must not change)",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // 5. Attempt to write to x0 (must remain 0)
        @(negedge clk);
        we = 1; waddr = 5'd0; wdata = 32'hFFFF_FFFF;
        @(posedge clk); #1;
        raddr1 = 5'd0; #1;
        $display("%4t |  %b  | %b  |  x%02d  | 0x%h | x%02d| 0x%h | x%02d| 0x%h | Write to x0 (stays 0)",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        $finish;
    end
endmodule
