`timescale 1ns/1ps

module regfile_tb;
    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (
        .clk(clk), .we(we),
        .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
        .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2)
    );

    // 10 ns clock period (rising edges at 5, 15, 25, 35, 45, 55 ns)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        $display("Time | clk | we | waddr |   wdata    | raddr1 |   rdata1   | raddr2 |   rdata2");
        $display("-----+-----+----+-------+------------+--------+------------+--------+-----------");
        $monitor("%4t |  %b  | %b  |  %2d   | 0x%08h |   %2d   | 0x%08h |   %2d   | 0x%08h",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        we = 0; waddr = 5'd0; wdata = 32'd0;
        raddr1 = 5'd1; raddr2 = 5'd2;

        // 1. Attempt write with we = 0 across rising edge at 5 ns (should NOT write)
        #2;
        waddr = 5'd1; wdata = 32'hAAAA_1111; we = 1'b0;
        #6; // now t = 8 ns (passed posedge at 5 ns)

        // 2. Set we = 1 while clk is falling/low (t = 8 -> 12 ns): should NOT write until posedge at 15 ns
        we = 1'b1; waddr = 5'd1; wdata = 32'h1234_5678;
        #5; // now t = 13 ns (before posedge at 15 ns; rdata1 should still be 0)
        #4; // now t = 17 ns (after posedge at 15 ns; rdata1 should now be 0x12345678)

        // 3. Write to x2 on posedge at 25 ns
        waddr = 5'd2; wdata = 32'hCAFE_BABE;
        #10; // now t = 27 ns (rdata2 should be 0xCAFEBABE)

        // 4. Verify combinational read ports: switch raddr1/raddr2 mid-cycle without waiting for posedge
        we = 1'b0;
        raddr1 = 5'd2; raddr2 = 5'd1;
        #3; // t = 30 ns (falling edge): rdata1 = 0xCAFEBABE, rdata2 = 0x12345678

        // 5. Attempt write to x0 (waddr = 0, we = 1) across posedge at 35 ns
        we = 1'b1; waddr = 5'd0; wdata = 32'hDEAD_BEEF;
        raddr1 = 5'd0; raddr2 = 5'd0;
        #10; // now t = 40 ns (after posedge at 35 ns: both rdata1 and rdata2 must remain 0)

        #10;
        $finish;
    end
endmodule
