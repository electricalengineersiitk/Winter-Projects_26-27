
module regfile_tb;

    reg clk;
    reg we;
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

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        we = 0;
        waddr = 0;
        wdata = 0;
        raddr1 = 0;
        raddr2 = 0;

        // Write 100 into register 5
        @(negedge clk);
        we = 1;
        waddr = 5;
        wdata = 100;

        @(negedge clk);
        we = 0;
        raddr1 = 5;
        #1;

        // Write 200 into register 10
        @(negedge clk);
        we = 1;
        waddr = 10;
        wdata = 200;

        @(negedge clk);
        we = 0;
        raddr1 = 5;
        raddr2 = 10;
        #1;

        // Attempt to write into register 0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 999;

        @(negedge clk);
        we = 0;
        raddr1 = 0;
        #1;

        $finish;
    end

    initial begin
        $monitor("Time=%0t WE=%b WADDR=%d WDATA=%d RADDR1=%d RDATA1=%d RADDR2=%d RDATA2=%d",
                 $time, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);
    end
    initial begin
    $dumpfile("regfile.vcd");
    $dumpvars(0, regfile_tb);
end

endmodule
