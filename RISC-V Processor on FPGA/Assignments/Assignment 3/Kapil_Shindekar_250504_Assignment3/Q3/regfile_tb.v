`timescale 1ns/1ps

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer pass_count;
    integer fail_count;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // 10 ns clock period
    initial clk = 0;
    always #5 clk = ~clk;

    task check_reads;
        input [31:0]  exp1;
        input [31:0]  exp2;
        input [191:0] label;
        begin
            if (rdata1 === exp1 && rdata2 === exp2) begin
                pass_count = pass_count + 1;
                $display("PASS | %0t | %-24s | ra1=%2d rd1=%h | ra2=%2d rd2=%h",
                         $time, label, raddr1, rdata1, raddr2, rdata2);
            end else begin
                fail_count = fail_count + 1;
                $display("FAIL | %0t | %-24s | ra1=%2d rd1=%h (exp %h) | ra2=%2d rd2=%h (exp %h)",
                         $time, label, raddr1, rdata1, exp1, raddr2, rdata2, exp2);
            end
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        $timeformat(-9, 0, " ns", 6);

        pass_count = 0;
        fail_count = 0;
        we     = 1'b0;
        raddr1 = 5'd0;
        raddr2 = 5'd1;
        waddr  = 5'd0;
        wdata  = 32'd0;

        // 1. Verify registers initialize to 0 (no X)
        #1;
        check_reads(32'd0, 32'd0, "Init x0 and x1 == 0");

        // 2. Write x1, x2, and x31 on rising clock edges
        @(negedge clk);
        we = 1'b1; waddr = 5'd1; wdata = 32'hDEAD_BEEF;
        @(posedge clk); #1;

        @(negedge clk);
        we = 1'b1; waddr = 5'd2; wdata = 32'h1234_5678;
        @(posedge clk); #1;

        @(negedge clk);
        we = 1'b1; waddr = 5'd31; wdata = 32'hCAFE_BABE;
        @(posedge clk); #1;

        we = 1'b0;

        // 3. Verify both combinational read ports update without a clock edge
        raddr1 = 5'd1; raddr2 = 5'd2;
        #1;
        check_reads(32'hDEAD_BEEF, 32'h1234_5678, "Comb read x1, x2");

        raddr1 = 5'd31; raddr2 = 5'd1;
        #1;
        check_reads(32'hCAFE_BABE, 32'hDEAD_BEEF, "Comb switch x31, x1");

        raddr1 = 5'd2; raddr2 = 5'd2;
        #1;
        check_reads(32'h1234_5678, 32'h1234_5678, "Same reg both ports");

        // 4. Verify write enable (we = 0 prevents write on posedge clk)
        @(negedge clk);
        we = 1'b0; waddr = 5'd1; wdata = 32'hFFFF_FFFF;
        raddr1 = 5'd1; raddr2 = 5'd2;
        @(posedge clk); #1;
        check_reads(32'hDEAD_BEEF, 32'h1234_5678, "we=0 blocks write x1");

        // 5. Verify writes happen ONLY on the rising edge (not on falling edge)
        @(posedge clk); #1; // clk is now high
        we = 1'b1; waddr = 5'd5; wdata = 32'hA5A5_5A5A;
        raddr1 = 5'd5; raddr2 = 5'd0;
        #1;
        check_reads(32'h0000_0000, 32'h0000_0000, "Before negedge (no wr)");
        @(negedge clk); #1; // falling edge must NOT write
        check_reads(32'h0000_0000, 32'h0000_0000, "After negedge (no wr)");
        @(posedge clk); #1; // rising edge MUST write
        check_reads(32'hA5A5_5A5A, 32'h0000_0000, "After posedge (wr ok)");

        // 6. Attempt write to x0 and verify it stays zero on both ports
        @(negedge clk);
        we = 1'b1; waddr = 5'd0; wdata = 32'hFFFF_FFFF;
        raddr1 = 5'd0; raddr2 = 5'd0;
        @(posedge clk); #1;
        check_reads(32'h0000_0000, 32'h0000_0000, "Write x0 stays 0");

        // Extra check: ensure normal register x5 wasn't affected
        we = 1'b0;
        raddr1 = 5'd5; raddr2 = 5'd0;
        #1;
        check_reads(32'hA5A5_5A5A, 32'h0000_0000, "x5 intact, x0 still 0");

        #5;
        $display("Summary: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end
endmodule
