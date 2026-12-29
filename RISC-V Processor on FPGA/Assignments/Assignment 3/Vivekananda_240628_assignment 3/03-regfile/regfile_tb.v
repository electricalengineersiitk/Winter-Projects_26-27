`timescale 1ns/1ps

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer case_number;

    regfile dut (
        .clk(clk), .we(we), .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
        .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2)
    );

    task expect_reads;
        input [31:0] expected1, expected2;
        begin
            case_number = case_number + 1;
            #1; // Let combinational reads and nonblocking writes settle.
            if (rdata1 !== expected1 || rdata2 !== expected2)
                $fatal(1, "case %0d at %0t: x%0d=%h x%0d=%h, expected %h and %h",
                       case_number, $time, raddr1, rdata1, raddr2, rdata2,
                       expected1, expected2);
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(1, regfile_tb);
        case_number = 0;
        clk = 0;
        we = 0;
        waddr = 0;
        wdata = 0;
        raddr1 = 0;
        raddr2 = 0;
        expect_reads(32'd0, 32'd0);

        // Initialize two writable registers before reading them.
        we = 1;
        waddr = 5'd5;
        wdata = 32'h1234_5678;
        #4; clk = 1;
        #5; clk = 0;
        waddr = 5'd31;
        wdata = 32'h89ab_cdef;
        #5; clk = 1;
        raddr1 = 5'd5;
        raddr2 = 5'd31;
        expect_reads(32'h1234_5678, 32'h89ab_cdef);
        #4;

        // Change both read addresses while holding the clock high.
        raddr1 = 5'd31;
        raddr2 = 5'd5;
        expect_reads(32'h89ab_cdef, 32'h1234_5678);
        #4;

        // A pending write takes effect only at the next rising edge.
        waddr = 5'd5;
        wdata = 32'hfeed_cafe;
        expect_reads(32'h89ab_cdef, 32'h1234_5678);
        #2; clk = 0;
        expect_reads(32'h89ab_cdef, 32'h1234_5678);
        #4; clk = 1;
        expect_reads(32'h89ab_cdef, 32'hfeed_cafe);

        // A rising edge with write enable low leaves the stored value intact.
        #4; clk = 0;
        we = 0;
        wdata = 32'hdead_beef;
        #5; clk = 1;
        expect_reads(32'h89ab_cdef, 32'hfeed_cafe);

        // Both ports still see zero after a write attempt to x0.
        #4; clk = 0;
        we = 1;
        waddr = 5'd0;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        #5; clk = 1;
        expect_reads(32'd0, 32'd0);

        $display("PASS: %0d register-file checks", case_number);
        $finish;
    end
endmodule
