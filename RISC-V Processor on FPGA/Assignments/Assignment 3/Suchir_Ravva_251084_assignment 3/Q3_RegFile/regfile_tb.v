// Assignment 3 - Q3: Register file testbench (self-checking)
// Suchir Ravva, 251084
`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer tests = 0;
    integer fails = 0;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // clock: 10 ns period
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check(input [8*56:1] name, input [31:0] actual, input [31:0] expected);
        begin
            tests = tests + 1;
            if (actual === expected)
                $display("PASS [t=%0t] %-56s got %h", $time, name, actual);
            else begin
                fails = fails + 1;
                $display("FAIL [t=%0t] %-56s got %h, expected %h", $time, name, actual, expected);
            end
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;

        // ---- 1. write and read registers ----
        @(negedge clk);                 // t = 5
        we = 1; waddr = 5'd1; wdata = 32'hDEAD_BEEF;   // write x1 at next rising edge (t = 10)
        @(negedge clk);                 // t = 15
        waddr = 5'd2; wdata = 32'h1234_5678;           // write x2 at next rising edge (t = 20)
        @(negedge clk);                 // t = 25
        we = 0;
        raddr1 = 5'd1; raddr2 = 5'd2;
        #1;
        check("1a. x1 holds DEADBEEF after write", rdata1, 32'hDEAD_BEEF);
        check("1b. x2 holds 12345678 after write", rdata2, 32'h1234_5678);

        // ---- 2. both combinational read ports, change addresses mid-cycle ----
        #2;                             // t = 28, clk is low
        raddr1 = 5'd2; raddr2 = 5'd1;   // swap addresses while clk == 0
        #1;                             // t = 29, still before any clock edge
        $display("    (clk = %b at t=%0t)", clk, $time);
        check("2a. read ports swapped mid-cycle: rdata1 = x2", rdata1, 32'h1234_5678);
        check("2b. read ports swapped mid-cycle: rdata2 = x1", rdata2, 32'hDEAD_BEEF);
        #1;                             // t = 30
        raddr1 = 5'd1; raddr2 = 5'd2;
        #1;
        check("2c. rdata1 follows raddr1 back to x1", rdata1, 32'hDEAD_BEEF);
        check("2d. rdata2 follows raddr2 back to x2", rdata2, 32'h1234_5678);

        // ---- 3. write enable: we = 0 must block the write ----
        @(negedge clk);                 // t = 35
        we = 0; waddr = 5'd1; wdata = 32'hAAAA_AAAA;   // attempt to overwrite x1
        @(negedge clk);                 // t = 45, a rising edge (t = 40) has passed
        check("3.  we = 0: x1 unchanged after rising edge", rdata1, 32'hDEAD_BEEF);

        // ---- 4. writes happen only on the rising edge ----
        we = 1; waddr = 5'd3; wdata = 32'hCAFE_BABE;   // set right after falling edge, clk == 0
        raddr1 = 5'd3;
        #2;                             // t = 47, before the rising edge at t = 50
        check("4a. before rising edge: x3 not written yet", rdata1, 32'h0000_0000);
        @(posedge clk);                 // t = 50
        #1;
        check("4b. after rising edge: x3 holds CAFEBABE", rdata1, 32'hCAFE_BABE);
        @(negedge clk);                 // t = 55
        we = 0;

        // ---- 5. attempted write to x0 ----
        @(negedge clk);                 // t = 65
        we = 1; waddr = 5'd0; wdata = 32'hFFFF_FFFF;
        raddr1 = 5'd0; raddr2 = 5'd0;
        @(negedge clk);                 // t = 75, rising edge (t = 70) has passed
        we = 0;
        check("5a. write to x0 ignored: rdata1 (x0) = 0", rdata1, 32'd0);
        check("5b. write to x0 ignored: rdata2 (x0) = 0", rdata2, 32'd0);
        raddr1 = 5'd1; raddr2 = 5'd3;
        #1;
        check("5c. x1 still DEADBEEF", rdata1, 32'hDEAD_BEEF);
        check("5d. x3 still CAFEBABE", rdata2, 32'hCAFE_BABE);

        #9;
        $display("--------------------------------------------------------------");
        $display("RegFile testbench: %0d checks, %0d passed, %0d failed", tests, tests - fails, fails);
        if (fails == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
