`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    integer errors = 0;
    integer i;

    // clock 
    initial clk = 0;
    always #5 clk = ~clk;          // 10 ns period

    // checker
    task check1(input [31:0] expected, input [255:0] msg);
        begin
            if (rdata1 !== expected) begin
                errors = errors + 1;
                $display("FAIL @%0t: %0s | rdata1=%h expected=%h", $time, msg, rdata1, expected);
            end else
                $display("PASS @%0t: %0s", $time, msg);
        end
    endtask

    task check2(input [31:0] expected, input [255:0] msg);
        begin
            if (rdata2 !== expected) begin
                errors = errors + 1;
                $display("FAIL @%0t: %0s | rdata2=%h expected=%h", $time, msg, rdata2, expected);
            end else
                $display("PASS @%0t: %0s", $time, msg);
        end
    endtask

    // write one register (inputs set at negedge, captured at next posedge)
    task write_reg(input [4:0] a, input [31:0] d);
        begin
            @(negedge clk);
            we = 1; waddr = a; wdata = d;
            @(posedge clk);
            #1 we = 0;
        end
    endtask

    initial begin
        $dumpfile("regfile_tb.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        #12;

        // Test 1: basic write, read on both ports
        write_reg(5'd5,  32'hDEADBEEF);
        write_reg(5'd10, 32'hCAFEBABE);
        raddr1 = 5'd5; raddr2 = 5'd10;
        #1;
        check1(32'hDEADBEEF, "T1 read x5 on port 1");
        check2(32'hCAFEBABE, "T1 read x10 on port 2");

        // Test 2: reads are combinational (no clock needed)
        raddr1 = 5'd10; raddr2 = 5'd5;
        #1;   // well inside the clock cycle, no clock edge
        check1(32'hCAFEBABE, "T2 combinational read, port 1 swapped");
        check2(32'hDEADBEEF, "T2 combinational read, port 2 swapped");

        // both ports reading same register
        raddr1 = 5'd5; raddr2 = 5'd5;
        #1;
        check1(32'hDEADBEEF, "T2 same reg on port 1");
        check2(32'hDEADBEEF, "T2 same reg on port 2");

        //Test 3: write enable = 0 must not write
        @(negedge clk);
        we = 0; waddr = 5'd5; wdata = 32'h11111111;
        raddr1 = 5'd5;
        @(posedge clk); #1;
        check1(32'hDEADBEEF, "T3 we=0, x5 unchanged after posedge");

        //Test 4: write happens only on the rising edge 
        // 4a: no change before the edge
        @(negedge clk);
        raddr1 = 5'd7;
        write_reg(5'd7, 32'hA5A5A5A5);       // first give x7 a known value
        @(negedge clk);
        we = 1; waddr = 5'd7; wdata = 32'h5A5A5A5A;
        #2;
        check1(32'hA5A5A5A5, "T4a we=1 but no posedge yet: old value kept");
        // glitch wdata while clock is low; only value at posedge should be captured
        wdata = 32'h12345678; #1;
        wdata = 32'h0F0F0F0F; #1;
        @(posedge clk); #1;
        check1(32'h0F0F0F0F, "T4b value present at posedge is captured");
        we = 0;

        // 4c: write enable asserted after posedge, deasserted before next posedge -> no write
        @(posedge clk); #1;
        we = 1; waddr = 5'd9; wdata = 32'hFFFF0000;
        raddr2 = 5'd9;
        @(negedge clk); #1;
        check2(32'h0, "T4c no write on falling edge (x9 still 0)");
        #2 we = 0;
        @(posedge clk); #1;
        check2(32'h0, "T4c we deasserted before posedge: x9 still 0");

        //Test 5: write to x0 must be ignored 
        @(negedge clk);
        we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF;
        raddr1 = 5'd0; raddr2 = 5'd0;
        @(posedge clk); #1;
        check1(32'h0, "T5 x0 stays zero after write (port 1)");
        check2(32'h0, "T5 x0 stays zero after write (port 2)");
        we = 0;
        #10;
        check1(32'h0, "T5 x0 still zero later");

        // Test 6: write all x1..x31, read back 
        for (i = 1; i < 32; i = i + 1)
            write_reg(i[4:0], 32'h1000_0000 + i);
        for (i = 1; i < 32; i = i + 1) begin
            raddr1 = i[4:0];
            raddr2 = 5'd31 - i[4:0] + 5'd1; // x31..x1 on other port (i=1 -> 31)
            #1;
            check1(32'h1000_0000 + i, "T6 readback port 1");
            if (raddr2 != 0)
                check2(32'h1000_0000 + raddr2, "T6 readback port 2");
        end
        #10;
        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        $finish;
    end
endmodule