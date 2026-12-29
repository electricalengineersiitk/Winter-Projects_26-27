`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer errors = 0;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    initial clk = 0;
    always #5 clk = ~clk;   // 10 ns period, rising edges at 5, 15, 25...

    task expect1(input [31:0] exp, input [255:0] name);
        begin
            if (rdata1 !== exp) begin
                $display("FAIL %-34s rdata1=%h exp=%h", name, rdata1, exp); errors = errors + 1;
            end else $display("PASS %-34s rdata1=%h", name, rdata1);
        end
    endtask
    task expect2(input [31:0] exp, input [255:0] name);
        begin
            if (rdata2 !== exp) begin
                $display("FAIL %-34s rdata2=%h exp=%h", name, rdata2, exp); errors = errors + 1;
            end else $display("PASS %-34s rdata2=%h", name, rdata2);
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;
        #1;

        // 1. Write x5 and x10 with we=1 on rising edges
        @(negedge clk); we = 1; waddr = 5'd5;  wdata = 32'hDEADBEEF;
        @(negedge clk); waddr = 5'd10; wdata = 32'h12345678;
        @(negedge clk); we = 0;

        // 2. Read both ports combinationally (address change -> data, no clock)
        raddr1 = 5'd5;  raddr2 = 5'd10; #1;
        expect1(32'hDEADBEEF, "read x5  on port 1");
        expect2(32'h12345678, "read x10 on port 2");
        raddr1 = 5'd10; raddr2 = 5'd5;  #1;
        expect1(32'h12345678, "swap: x10 on port 1");
        expect2(32'hDEADBEEF, "swap: x5  on port 2");
        raddr1 = 5'd7; #1;
        expect1(32'd0,        "unwritten x7 reads 0");

        // 3. Write enable: we=0 must not write
        @(negedge clk); we = 0; waddr = 5'd7; wdata = 32'hCAFEBABE; raddr1 = 5'd7;
        @(posedge clk); #1;
        expect1(32'd0,        "we=0: x7 unchanged");

        // 4. Write only on rising edge: set we=1 and data mid-cycle, check no change before edge
        @(negedge clk); we = 1; waddr = 5'd7; wdata = 32'hCAFEBABE; raddr1 = 5'd7; #2;
        expect1(32'd0,        "before posedge: x7 still 0");
        @(negedge clk);   // falling edge must not write either; check just after posedge
        expect1(32'hCAFEBABE, "after posedge: x7 written");
        // changing wdata/we between edges must not alter stored value
        wdata = 32'h0BADF00D; #2;
        expect1(32'hCAFEBABE, "wdata change between edges: held");
        we = 0;

        // 5. Overwrite an existing register
        @(negedge clk); we = 1; waddr = 5'd5; wdata = 32'hA5A5A5A5; raddr1 = 5'd5;
        @(posedge clk); #1;
        expect1(32'hA5A5A5A5, "overwrite x5");
        @(negedge clk); we = 0;

        // 6. Write to x0 must stay zero
        @(negedge clk); we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF; raddr1 = 5'd0; raddr2 = 5'd0;
        @(posedge clk); #1;
        expect1(32'd0,        "write to x0 ignored (port 1)");
        expect2(32'd0,        "write to x0 ignored (port 2)");
        @(negedge clk); we = 0;

        // 7. Same register on both ports; all-ones data; x31
        @(negedge clk); we = 1; waddr = 5'd31; wdata = 32'hFFFFFFFF;
        @(negedge clk); we = 0; raddr1 = 5'd31; raddr2 = 5'd31; #1;
        expect1(32'hFFFFFFFF, "x31 port 1");
        expect2(32'hFFFFFFFF, "x31 port 2");

        // Earlier registers intact
        raddr1 = 5'd10; raddr2 = 5'd7; #1;
        expect1(32'h12345678, "x10 intact");
        expect2(32'hCAFEBABE, "x7 intact");

        #10;
        if (errors == 0) $display("ALL REGFILE TESTS PASSED");
        else             $display("%0d REGFILE TEST(S) FAILED", errors);
        $finish;
    end
endmodule
