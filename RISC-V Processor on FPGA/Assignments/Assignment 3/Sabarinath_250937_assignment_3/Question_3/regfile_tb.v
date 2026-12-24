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

    task expect1(input [31:0] exp, input [127:0] name);
        begin
            if (rdata1 !== exp) begin errors = errors + 1;
                $display("FAIL %0s: rdata1=%h exp=%h", name, rdata1, exp); end
            else $display("PASS %0s: rdata1=%h", name, rdata1);
        end
    endtask
    task expect2(input [31:0] exp, input [127:0] name);
        begin
            if (rdata2 !== exp) begin errors = errors + 1;
                $display("FAIL %0s: rdata2=%h exp=%h", name, rdata2, exp); end
            else $display("PASS %0s: rdata2=%h", name, rdata2);
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;
        #1;

        //Write x5 and x10
        @(negedge clk); we = 1; waddr = 5'd5;  wdata = 32'hDEADBEEF;
        @(negedge clk); waddr = 5'd10; wdata = 32'h12345678;
        @(negedge clk); we = 0;

        //Combinational reads on both ports
        raddr1 = 5'd5;  raddr2 = 5'd10; #1;
        expect1(32'hDEADBEEF, "read x5 port1");
        expect2(32'h12345678, "read x10 port2");
        raddr1 = 5'd10; raddr2 = 5'd5;  #1;
        expect1(32'h12345678, "swap port1");
        expect2(32'hDEADBEEF, "swap port2");
        raddr1 = 5'd7; #1;
        expect1(32'd0, "unwritten x7");

        //Write enable low: no write even with a clock edge
        @(negedge clk); we = 0; waddr = 5'd5; wdata = 32'hAAAAAAAA;
        @(negedge clk); raddr1 = 5'd5; #1;
        expect1(32'hDEADBEEF, "we=0 keeps x5");

        //Write only on rising edge
        @(negedge clk); raddr1 = 5'd20; we = 1; waddr = 5'd20; wdata = 32'hCAFEBABE; #1;
        expect1(32'd0, "before posedge");
        @(posedge clk); #1;
        expect1(32'hCAFEBABE, "after posedge");
        wdata = 32'h11111111; #1;
        expect1(32'hCAFEBABE, "clk high, wdata change");
        @(negedge clk); wdata = 32'h22222222; #1;
        expect1(32'hCAFEBABE, "falling edge no write");
        we = 0;

        //Write to x0 stays zero
        @(negedge clk); we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF; raddr1 = 5'd0; raddr2 = 5'd0;
        @(posedge clk); #1;
        expect1(32'd0, "x0 port1");
        expect2(32'd0, "x0 port2");
        @(negedge clk); we = 0;

        //Both ports read the same register
        raddr1 = 5'd20; raddr2 = 5'd20; #1;
        expect1(32'hCAFEBABE, "same reg port1");
        expect2(32'hCAFEBABE, "same reg port2");

        if (errors == 0) $display("ALL REGFILE TESTS PASSED");
        else             $display("%0d REGFILE TESTS FAILED", errors);
        #10 $finish;
    end
endmodule