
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

    
    always #5 clk = ~clk;

    initial begin

        
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        
        clk = 0;
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        #2;

        // TEST : Write 100 into register x1
        @(negedge clk);
        we = 1;
        waddr = 1;
        wdata = 32'd100;

        // Before rising edge, register should not change
        #2;
        raddr1 = 1;
        #1;
        $display("Before rising edge: rdata1 = %d", rdata1);

        // Wait for rising edge
        @(posedge clk);
        #1;
        $display("After writing x1: rdata1 = %d", rdata1);


        // TEST : Write 200 into register x2
        @(negedge clk);
        waddr = 2;
        wdata = 32'd200;

        @(posedge clk);
        #1;

        // Read both registers simultaneously
        raddr1 = 1;
        raddr2 = 2;
        #1;

        $display("Read port 1 (x1) = %d", rdata1);
        $display("Read port 2 (x2) = %d", rdata2);


        // TEST : Write enable = 0
        @(negedge clk);
        we = 0;
        waddr = 1;
        wdata = 32'd500;

        @(posedge clk);
        #1;

        raddr1 = 1;
        #1;

        $display("After write with we=0, x1 = %d", rdata1);


        // TEST : Verify combinational reading
        // Change read addresses without waiting for clock
        raddr1 = 2;
        raddr2 = 1;
        #1;

        $display("Combinational read port 1 = %d", rdata1);
        $display("Combinational read port 2 = %d", rdata2);


        // Test: Attempt writing to x0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 32'd99;

        @(posedge clk);
        #1;

        raddr1 = 0;
        raddr2 = 1;
        #1;

        $display("Read x0 = %d", rdata1);
        $display("Read x1 = %d", rdata2);


        // TEST : Write enable = 1 again
        // Write 300 into x3
        @(negedge clk);
        waddr = 3;
        wdata = 32'd300;

        @(posedge clk);
        #1;

        raddr1 = 3;
        #1;

        $display("After writing x3 = %d", rdata1);

        $display("Simulation completed");

        $finish;

    end

endmodule
