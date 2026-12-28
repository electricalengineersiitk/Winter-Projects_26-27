`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // Clock generation: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

        // --- 1. Verify all registers start at 0 (combinational read, no clock needed) ---
        raddr1 = 5'd3; raddr2 = 5'd7;
        #1;
        $display("t=%0t Initial: rdata1(x3)=%d rdata2(x7)=%d", $time, rdata1, rdata2);

        // --- 2. Write x5 = 42 on rising edge, we = 1 ---
        @(negedge clk);
        we = 1; waddr = 5'd5; wdata = 32'd42;
        @(posedge clk); // write happens here
        @(negedge clk);
        we = 0;

        // Read x5 back (combinational read)
        raddr1 = 5'd5;
        #1;
        $display("t=%0t After write: rdata1(x5)=%d (expected 42)", $time, rdata1);

        // --- 3. Test both read ports simultaneously ---
        @(negedge clk);
        we = 1; waddr = 5'd10; wdata = 32'd123;
        @(posedge clk);
        @(negedge clk);
        we = 0;
        raddr1 = 5'd5;  raddr2 = 5'd10;
        #1;
        $display("t=%0t Dual read: rdata1(x5)=%d (expected 42), rdata2(x10)=%d (expected 123)",
                  $time, rdata1, rdata2);

        // --- 4. Test write enable gating: attempt write with we=0, value should NOT change ---
        @(negedge clk);
        we = 0; waddr = 5'd5; wdata = 32'd999;
        @(posedge clk);
        @(negedge clk);
        raddr1 = 5'd5;
        #1;
        $display("t=%0t we=0 write attempt: rdata1(x5)=%d (expected still 42)", $time, rdata1);

        // --- 5. Test write only occurs on rising edge: change wdata mid-cycle, after posedge only ---
        @(negedge clk);
        we = 1; waddr = 5'd8; wdata = 32'd11;
        @(posedge clk); // x8 <= 11 captured here
        #1 wdata = 32'd999; // change wdata right after edge, should not affect already-latched value
        @(negedge clk);
        we = 0;
        raddr1 = 5'd8;
        #1;
        $display("t=%0t Edge-only write: rdata1(x8)=%d (expected 11, not 999)", $time, rdata1);

        // --- 6. Attempt to write x0, verify it remains zero ---
        @(negedge clk);
        we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF;
        @(posedge clk);
        @(negedge clk);
        we = 0;
        raddr1 = 5'd0; raddr2 = 5'd0;
        #1;
        $display("t=%0t Write to x0 attempted: rdata1(x0)=%d rdata2(x0)=%d (expected 0, 0)",
                  $time, rdata1, rdata2);

        $finish;
    end

endmodule
