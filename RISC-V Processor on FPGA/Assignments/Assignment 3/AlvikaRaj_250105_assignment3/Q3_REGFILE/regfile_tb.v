
`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;

    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;

    wire [31:0] rdata1, rdata2;

    regfile dut (
        .clk(clk),
        .we(we),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    task expect_read;
        input [4:0] addr1, addr2;
        input [31:0] exp1, exp2;

        begin
            raddr1 = addr1;
            raddr2 = addr2;
            #1;

            if (rdata1 !== exp1 || rdata2 !== exp2)
                $display("FAIL read x%0d=%h, x%0d=%h",
                         addr1, rdata1, addr2, rdata2);
            else
                $display("PASS read x%0d=%h, x%0d=%h",
                         addr1, rdata1, addr2, rdata2);
        end
    endtask

    initial begin

        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0;
        waddr = 0;
        wdata = 0;
        raddr1 = 0;
        raddr2 = 0;

        #2;
        expect_read(0, 0, 0, 0);

        // Write x5
        @(negedge clk);
        we = 1;
        waddr = 5;
        wdata = 32'h12345678;

        #1;
        if (rdata1 !== 0)
            $display("FAIL: Early write");
        else
            $display("PASS: No write before rising edge");

        @(posedge clk);
        #1;
        we = 0;

        expect_read(5, 0, 32'h12345678, 0);

        // Write x10
        @(negedge clk);
        we = 1;
        waddr = 10;
        wdata = 32'hDEADBEEF;

        @(posedge clk);
        #1;
        we = 0;

        expect_read(5, 10,
                    32'h12345678, 32'hDEADBEEF);

        // Write enable disabled
        @(negedge clk);
        we = 0;
        waddr = 5;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        expect_read(5, 10,
                    32'h12345678, 32'hDEADBEEF);

        // Attempt writing x0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;
        we = 0;

        expect_read(0, 5, 0, 32'h12345678);

        #10;
        $finish;

    end

endmodule
