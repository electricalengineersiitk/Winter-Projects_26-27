`timescale 1ns/1ps
`include "regfile.v"

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer errors = 0;
    integer i;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    initial clk = 0;
    always #5 clk = ~clk;

    task write_reg(input [4:0] a, input [31:0] d);
        begin
            @(negedge clk);
            waddr = a; wdata = d; we = 1;
            @(posedge clk);
            #1 we = 0;
        end
    endtask

    task check(input [4:0] a1, input [31:0] e1, input [4:0] a2, input [31:0] e2, input [255:0] name);
        begin
            raddr1 = a1; raddr2 = a2;
            #1;
            if (rdata1 !== e1 || rdata2 !== e2) begin
                errors = errors + 1;
                $display("%0s FAIL: x%0d=%h (exp %h), x%0d=%h (exp %h)", name, a1, rdata1, e1, a2, rdata2, e2);
            end else
                $display("%0s PASS", name);
        end
    endtask

    initial begin
        $dumpfile("regfile_tb.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        #2;

        write_reg(5'd5,  32'hDEADBEEF);
        write_reg(5'd10, 32'h12345678);
        check(5'd5, 32'hDEADBEEF, 5'd10, 32'h12345678, "Write/read x5,x10");

        check(5'd10, 32'h12345678, 5'd5, 32'hDEADBEEF, "Ports swapped");
        check(5'd5,  32'hDEADBEEF, 5'd5, 32'hDEADBEEF, "Same reg both ports");

        @(posedge clk); #1;
        raddr1 = 5'd5; #1;
        if (rdata1 !== 32'hDEADBEEF) begin errors = errors + 1; $display("Comb read FAIL"); end
        raddr1 = 5'd10; #1;
        if (rdata1 !== 32'h12345678) begin errors = errors + 1; $display("Comb read FAIL"); end
        else $display("Combinational read PASS");

        @(negedge clk);
        waddr = 5'd5; wdata = 32'hFFFFFFFF; we = 0;
        @(posedge clk); #1;
        check(5'd5, 32'hDEADBEEF, 5'd10, 32'h12345678, "WE=0 no write");

        @(negedge clk);
        waddr = 5'd7; wdata = 32'hAAAA5555; we = 1;
        check(5'd7, 32'h00000000, 5'd0, 32'h0, "No write before posedge");
        @(posedge clk); #1;
        check(5'd7, 32'hAAAA5555, 5'd0, 32'h0, "Write after posedge");
        wdata = 32'h0BADF00D; #1;
        check(5'd7, 32'hAAAA5555, 5'd0, 32'h0, "No write on negedge");
        we = 0;

        write_reg(5'd0, 32'hFFFFFFFF);
        check(5'd0, 32'h0, 5'd0, 32'h0, "x0 stays zero");

        for (i = 1; i < 32; i = i + 1)
            write_reg(i[4:0], 32'hA0000000 + i);
        for (i = 1; i < 32; i = i + 1)
            check(i[4:0], 32'hA0000000 + i, 5'd0 - i[4:0], 32'hA0000000 + (32 - i), "Full readback");
        check(5'd0, 32'h0, 5'd0, 32'h0, "x0 after full write");

        if (errors == 0) $display("ALL TESTCASES PASSED");
        else             $display("TESTS FAILED: %0d errors", errors);
        $finish;
    end
endmodule
