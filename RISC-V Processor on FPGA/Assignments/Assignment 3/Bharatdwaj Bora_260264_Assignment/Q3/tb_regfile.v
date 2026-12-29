`timescale 1ns/1ps

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer checks;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    always #5 clk = ~clk;

    task check_read1;
        input [31:0] expected;
        input [160*8-1:0] label;
        begin
            #1;
            checks = checks + 1;
            if (rdata1 !== expected) begin
                $display("FAIL read port 1 %0s: got %h expected %h", label, rdata1, expected);
                $fatal(1);
            end
            $display("PASS read port 1 %0s: %h", label, rdata1);
        end
    endtask

    task check_read2;
        input [31:0] expected;
        input [160*8-1:0] label;
        begin
            #1;
            checks = checks + 1;
            if (rdata2 !== expected) begin
                $display("FAIL read port 2 %0s: got %h expected %h", label, rdata2, expected);
                $fatal(1);
            end
            $display("PASS read port 2 %0s: %h", label, rdata2);
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        checks = 0;
        clk = 0;
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        // A write with enable low must not change the selected register.
        @(negedge clk);
        raddr1 = 5'd5;
        waddr = 5'd5;
        wdata = 32'h11112222;
        we = 0;
        @(posedge clk);
        check_read1(32'h00000000, "write enable low leaves x5 unchanged");

        // Enable a write while the clock is low. Asynchronous reads stay old
        // until the next rising edge, then both read ports observe the value.
        @(negedge clk);
        we = 1;
        waddr = 5'd5;
        wdata = 32'h12345678;
        raddr1 = 5'd5;
        raddr2 = 5'd5;
        check_read1(32'h00000000, "no write before rising edge");
        @(posedge clk);
        #1;
        check_read1(32'h12345678, "x5 updated on rising edge");
        check_read2(32'h12345678, "second combinational read port");

        // Write a second register and read distinct values simultaneously.
        @(negedge clk);
        waddr = 5'd9;
        wdata = 32'hcafef00d;
        raddr1 = 5'd5;
        raddr2 = 5'd9;
        @(posedge clk);
        #1;
        check_read1(32'h12345678, "read port 1 x5");
        check_read2(32'hcafef00d, "read port 2 x9");

        // Attempt to write x0; it must remain the constant zero register.
        @(negedge clk);
        waddr = 5'd0;
        wdata = 32'hffffffff;
        raddr1 = 5'd0;
        raddr2 = 5'd9;
        @(posedge clk);
        #1;
        check_read1(32'h00000000, "x0 remains zero after attempted write");
        check_read2(32'hcafef00d, "x9 preserved after x0 write attempt");

        $display("Register file testbench passed %0d checks.", checks);
        $finish;
    end
endmodule
