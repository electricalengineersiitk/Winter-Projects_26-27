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
    always #5 clk = ~clk;

    task check(input [31:0] got, input [31:0] exp, input [8*40-1:0] name);
        begin
            if (got === exp)
                $display("PASS %0t %0s = %h", $time, name, got);
            else begin
                $display("FAIL %0t %0s = %h expected %h", $time, name, got, exp);
                errors = errors + 1;
            end
        end
    endtask

    task write(input [4:0] addr, input [31:0] data);
        begin
            @(negedge clk);
            we = 1; waddr = addr; wdata = data;
            @(negedge clk);
            we = 0;
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

        write(5'd1, 32'hDEADBEEF);
        write(5'd2, 32'h12345678);
        write(5'd31, 32'hCAFEBABE);

        raddr1 = 5'd1; raddr2 = 5'd2; #1;
        check(rdata1, 32'hDEADBEEF, "x1 on rdata1");
        check(rdata2, 32'h12345678, "x2 on rdata2");

        raddr1 = 5'd31; raddr2 = 5'd1; #1;
        check(rdata1, 32'hCAFEBABE, "x31 on rdata1");
        check(rdata2, 32'hDEADBEEF, "x1 on rdata2");

        @(negedge clk);
        we = 0; waddr = 5'd1; wdata = 32'hFFFFFFFF;
        @(negedge clk);
        raddr1 = 5'd1; #1;
        check(rdata1, 32'hDEADBEEF, "x1 after we=0");

        @(posedge clk);
        #2;
        we = 1; waddr = 5'd3; wdata = 32'hA5A5A5A5;
        raddr1 = 5'd3; #1;
        check(rdata1, 32'h00000000, "x3 before edge");
        #1 wdata = 32'h5A5A5A5A; #1;
        check(rdata1, 32'h00000000, "x3 after wdata change");
        @(posedge clk); #1;
        check(rdata1, 32'h5A5A5A5A, "x3 after rising edge");
        we = 0;

        write(5'd0, 32'hFFFFFFFF);
        raddr1 = 5'd0; raddr2 = 5'd0; #1;
        check(rdata1, 32'h00000000, "x0 on rdata1");
        check(rdata2, 32'h00000000, "x0 on rdata2");

        raddr1 = 5'd2; #1;
        check(rdata1, 32'h12345678, "rdata1 comb change");
        raddr2 = 5'd31; #1;
        check(rdata2, 32'hCAFEBABE, "rdata2 comb change");

        #10;
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
