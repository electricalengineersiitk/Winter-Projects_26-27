`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer errors;
    regfile dut (.clk(clk), .we(we), .raddr1(raddr1), .raddr2(raddr2),
                 .waddr(waddr), .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));
    initial clk = 0;
    always #5 clk = ~clk;
    task expect1(input [255:0] name, input [31:0] expected);
        begin
            if (rdata1 !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: rdata1=%h expected=%h", name, rdata1, expected);
            end else $display("PASS %0s: rdata1=%h", name, rdata1);
        end
    endtask
    task expect2(input [255:0] name, input [31:0] expected);
        begin
            if (rdata2 !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: rdata2=%h expected=%h", name, rdata2, expected);
            end else $display("PASS %0s: rdata2=%h", name, rdata2);
        end
    endtask
    initial begin
        $dumpfile("regfile.vcd"); $dumpvars(0, regfile_tb);
        errors = 0; we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;
        @(negedge clk);
        waddr = 5; wdata = 32'hAAAA5555; we = 1; raddr1 = 5;
        #1; expect1("x5 before posedge", 0);
        @(posedge clk); #1; expect1("x5 after posedge", 32'hAAAA5555);
        @(negedge clk);
        waddr = 10; wdata = 32'h12345678; we = 1;
        @(posedge clk); #1;
        raddr1 = 5; raddr2 = 10; #1;
        expect1("port1 x5", 32'hAAAA5555);
        expect2("port2 x10", 32'h12345678);
        @(negedge clk); we = 0; raddr1 = 10; raddr2 = 5; #1;
        expect1("combinational port1", 32'h12345678);
        expect2("combinational port2", 32'hAAAA5555);
        waddr = 7; wdata = 32'hDEADBEEF; raddr1 = 7;
        @(posedge clk); #1; expect1("write disabled x7", 0);
        @(negedge clk);
        waddr = 7; wdata = 32'h11111111; we = 1;
        #2; wdata = 32'h22222222;
        #1; expect1("x7 before rising edge", 0);
        @(posedge clk); #1; expect1("x7 sampled at rising edge", 32'h22222222);
        wdata = 32'h33333333; waddr = 8; raddr2 = 8; #1;
        expect1("x7 stable while high", 32'h22222222);
        expect2("x8 not written while high", 0);
        @(negedge clk); #1; expect2("x8 not written on negedge", 0); we = 0;
        @(negedge clk);
        waddr = 0; wdata = 32'hFFFFFFFF; we = 1; raddr1 = 0; raddr2 = 0;
        @(posedge clk); #1; expect1("x0 port1", 0); expect2("x0 port2", 0);
        @(negedge clk); we = 0; raddr1 = 5; raddr2 = 10; #1;
        expect1("x5 intact", 32'hAAAA5555); expect2("x10 intact", 32'h12345678);
        @(negedge clk); waddr = 31; wdata = 32'hFFFFFFFF; we = 1;
        @(posedge clk); #1; raddr1 = 31; raddr2 = 31; #1;
        expect1("x31 port1", 32'hFFFFFFFF); expect2("x31 port2", 32'hFFFFFFFF);
        we = 0; #10;
        if (errors == 0) $display("ALL REGFILE TESTS PASSED");
        else $fatal(1, "REGFILE TESTS FAILED: %0d", errors);
        $finish;
    end
endmodule
