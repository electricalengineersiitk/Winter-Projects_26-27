
`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;

    wire [31:0] rdata1, rdata2;

    // Instantiate register file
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

    // Generate clock (period = 10 ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        // Generate waveform
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Initialize inputs
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        #1;

        // TEST 1: Write 100 into x1
        @(negedge clk);
        we = 1;
        waddr = 1;
        wdata = 32'd100;
        raddr1 = 1;

        #1;
        $display("Before rising edge: x1 = %d (expected 0)", rdata1);

        @(posedge clk);
        #1;
        $display("After rising edge: x1 = %d (expected 100)", rdata1);


        // TEST 2: Write 200 into x2
        @(negedge clk);
        waddr = 2;
        wdata = 32'd200;
        raddr1 = 1;
        raddr2 = 2;

        @(posedge clk);
        #1;
        $display("Two read ports: rdata1 = %d, rdata2 = %d (expected 100, 200)",
                 rdata1, rdata2);


        // TEST 3: Combinational read
        // Change read addresses without waiting for a clock edge
        raddr1 = 2;
        raddr2 = 1;
        #1;
        $display("Combinational read: rdata1 = %d, rdata2 = %d (expected 200, 100)",
                 rdata1, rdata2);


        // TEST 4: Write enable disabled
        @(negedge clk);
        we = 0;
        waddr = 1;
        wdata = 32'd999;

        @(posedge clk);
        #1;
        raddr1 = 1;
        #1;
        $display("Write disabled: x1 = %d (expected 100)", rdata1);


        // TEST 5: Write only on rising edge
        @(negedge clk);
        we = 1;
        waddr = 1;
        wdata = 32'd555;

        #1;
        $display("Before next rising edge: x1 = %d (expected 100)", rdata1);

        @(posedge clk);
        #1;
        $display("After next rising edge: x1 = %d (expected 555)", rdata1);


        // TEST 6: Attempt to write into x0
        @(negedge clk);
        we = 1;
        waddr = 0;
        wdata = 32'hDEADBEEF;
        raddr1 = 0;
        raddr2 = 1;

        @(posedge clk);
        #1;
        $display("Attempt to write x0: x0 = %d (expected 0)", rdata1);
        $display("Check x1: x1 = %d (expected 555)", rdata2);

        $display("Simulation complete.");

        $finish;

    end

endmodule
