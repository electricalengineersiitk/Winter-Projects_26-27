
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

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        // Test 1: Write 100 to x1
        #2;
        we = 1;
        waddr = 1;
        wdata = 100;

        #10;

        // Read x1 through both read ports
        we = 0;
        raddr1 = 1;
        raddr2 = 1;
        #5;

        // Test 2: Write 200 to x2
        we = 1;
        waddr = 2;
        wdata = 200;

        #10;

        // Read x1 and x2 simultaneously
        we = 0;
        raddr1 = 1;
        raddr2 = 2;
        #5;

        // Test 3: Write enable disabled
        we = 0;
        waddr = 3;
        wdata = 300;
        #10;

        // Read x3 (should remain zero)
        raddr1 = 3;
        #5;

        // Test 4: Write to x0 (should be ignored)
        we = 1;
        waddr = 0;
        wdata = 999;
        #10;

        // Read x0 (should remain zero)
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        #5;

        // Test 5: Check write happens only at rising edge
               // Test 5: Check write happens only at rising edge
        we = 1;
        waddr = 4;
        wdata = 400;

        #1;
        raddr1 = 4;
        #1;       // Before rising edge
        #2;       // Cross rising edge
        we = 0;
        #5;

        $finish;
    end

endmodule
