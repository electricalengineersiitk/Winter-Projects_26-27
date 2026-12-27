`timescale 1ns/1ps

// Self-checking testbench for the register file.
// Tests:
//   1. write several registers, then read them back
//   2. both read ports at once (different registers, and the same register)
//   3. reads are combinational: address change -> new data with no clock edge
//   4. write enable: with we = 0 nothing is written
//   5. writes happen only on the RISING edge (not before it, not on the falling edge)
//   6. writing x0 is ignored: x0 always reads 0
//
// It only uses the module's ports (no internal signal names), so it also works
// with the register file from the class slides.
// "step" is an ASCII label for GTKWave: right-click it -> Data Format -> ASCII.

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    reg [8*12-1:0] step;      // current test, shown as ASCII in GTKWave
    integer errors = 0, checks = 0;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // 20 ns clock: rising edges at 10, 30, 50, ...
    initial clk = 0;
    always #10 clk = ~clk;

    task check(input [8*40-1:0] what, input [31:0] got, input [31:0] exp);
        begin
            checks = checks + 1;
            if (got !== exp) begin
                errors = errors + 1;
                $display("FAIL @%0d ns  %0s: got %h, expected %h", $time, what, got, exp);
            end else
                $display("PASS @%0d ns  %0s = %h", $time, what, got);
        end
    endtask

    // write one register: inputs change on the falling edge, write on the next rising edge
    task write_reg(input [4:0] addr, input [31:0] data);
        begin
            @(negedge clk);
            we = 1; waddr = addr; wdata = data;
            @(posedge clk); #1;
            we = 0;
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

        // ---- 1. write registers ----
        step = "WRITE";
        write_reg(5'd1,  32'h1111_1111);
        write_reg(5'd2,  32'h2222_2222);
        write_reg(5'd5,  32'hDEAD_BEEF);
        write_reg(5'd31, 32'hFFFF_FFFF);

        // ---- 2. read back on both ports ----
        step = "READ 2 PORTS";
        raddr1 = 5'd1;  raddr2 = 5'd2;  #4;
        check("x1 on port 1", rdata1, 32'h1111_1111);
        check("x2 on port 2", rdata2, 32'h2222_2222);
        raddr1 = 5'd5;  raddr2 = 5'd31; #4;
        check("x5 on port 1", rdata1, 32'hDEAD_BEEF);
        check("x31 on port 2", rdata2, 32'hFFFF_FFFF);
        raddr1 = 5'd5;  raddr2 = 5'd5;  #4;
        check("x5 on port 1 (same reg)", rdata1, 32'hDEAD_BEEF);
        check("x5 on port 2 (same reg)", rdata2, 32'hDEAD_BEEF);

        // ---- 3. combinational reads: clk does not change between these checks ----
        step = "COMB READ";
        @(posedge clk); #1;                       // clk is now high until the next falling edge
        raddr1 = 5'd1; raddr2 = 5'd31; #4;
        check("comb read x1  (port 1)", rdata1, 32'h1111_1111);
        check("comb read x31 (port 2)", rdata2, 32'hFFFF_FFFF);
        raddr1 = 5'd2; raddr2 = 5'd5;  #4;        // still the same clock level
        check("comb read x2  (port 1)", rdata1, 32'h2222_2222);
        check("comb read x5  (port 2)", rdata2, 32'hDEAD_BEEF);

        // ---- 4. write enable: we = 0 must not write ----
        step = "WE=0";
        @(negedge clk);
        we = 0; waddr = 5'd1; wdata = 32'hBADB_AD00;
        raddr1 = 5'd1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check("x1 after 2 edges with we=0", rdata1, 32'h1111_1111);

        // ---- 5. writes only on the rising edge ----
        step = "RISING EDGE";
        raddr1 = 5'd5;
        // inputs change just after a rising edge
        we = 1; waddr = 5'd5; wdata = 32'hCAFE_F00D; #4;
        check("x5 before next rising edge", rdata1, 32'hDEAD_BEEF);
        @(negedge clk); #1;
        check("x5 after falling edge", rdata1, 32'hDEAD_BEEF);
        @(posedge clk); #1;
        check("x5 after rising edge", rdata1, 32'hCAFE_F00D);
        // change wdata in the middle of a cycle: must wait for the next rising edge
        wdata = 32'h0BAD_C0DE; #4;
        check("x5 mid-cycle after wdata change", rdata1, 32'hCAFE_F00D);
        @(posedge clk); #1;
        check("x5 after next rising edge", rdata1, 32'h0BAD_C0DE);
        we = 0;

        // ---- 6. writes to x0 are ignored ----
        step = "WRITE x0";
        write_reg(5'd0, 32'hFFFF_FFFF);
        write_reg(5'd0, 32'h1234_5678);
        raddr1 = 5'd0; raddr2 = 5'd0; #4;
        check("x0 on port 1", rdata1, 32'd0);
        check("x0 on port 2", rdata2, 32'd0);
        raddr2 = 5'd1; #4;
        check("x1 unaffected by x0 write", rdata2, 32'h1111_1111);

        step = "DONE";
        #10;
        if (errors == 0) $display("ALL %0d CHECKS PASSED", checks);
        else             $display("%0d of %0d CHECKS FAILED", errors, checks);
        $finish;
    end
endmodule
