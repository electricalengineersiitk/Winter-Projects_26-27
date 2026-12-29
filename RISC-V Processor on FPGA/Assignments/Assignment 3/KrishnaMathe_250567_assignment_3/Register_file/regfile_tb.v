module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;  
    // raddr = register from which we read
    // waddr = register of register in which we write

    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    // rdata = data read from registers specified above.
    // wdata = data to be written.

    regfile dut (.clk(clk), .we(we),
    .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
    .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));
 
 // TODO: Generate clock, apply test cases and dump waveforms
    
    // Clock generation:
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        // Initialize inputs
        we = 0;
        waddr = 0;
        wdata = 0;
        raddr1 = 0;
        raddr2 = 0;

        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        $monitor("Time=%0t | clk=%b we=%b | waddr=%d wdata=%0d | raddr1=%d rdata1=%0d | raddr2=%d rdata2=%0d",
                 $time, clk, we, waddr, wdata,
                 raddr1, rdata1, raddr2, rdata2);

        // --------------------------------
        // Test 1: Write to x1
        // --------------------------------
        #2;
        we = 1;
        waddr = 1;
        wdata = 100;

        // Write happens at rising edge (t=5)
        #8;
        we = 0;

        // --------------------------------
        // Test 2: Write to x2
        // --------------------------------
        waddr = 2;
        wdata = 200;
        we = 1;

        // Write happens at rising edge (t=15)
        #8;
        we = 0;

        // --------------------------------
        // Test 3: Read using both ports
        // --------------------------------
        raddr1 = 1;
        raddr2 = 2;

        #2;

        // --------------------------------
        // Test 4: Combinational read
        // Change read addresses without waiting
        // for another clock edge
        // --------------------------------
        raddr1 = 2;
        raddr2 = 1;

        #2;

        // --------------------------------
        // Test 5: Write enable disabled
        // Attempt to write 300 into x1
        // --------------------------------
        we = 0;
        waddr = 1;
        wdata = 300;

        #10;

        raddr1 = 1;
        #2;

        // --------------------------------
        // Test 6: Write only on rising edge
        // --------------------------------
        we = 1;
        waddr = 3;
        wdata = 400;

        // At t=39, clock is low.
        // Check before the next rising edge.
        #2;
        raddr1 = 3;

        #2;
        // Still before rising edge at t=45
        $display("Before rising edge: x3 = %d", rdata1);

        #3;
        // Rising edge at t=45: write occurs

        #1;
        $display("After rising edge: x3 = %d", rdata1);

        // --------------------------------
        // Test 7: Attempt to write to x0
        // --------------------------------
        we = 1;
        waddr = 0;
        wdata = 999;

        #10;

        we = 0;
        raddr1 = 0;
        raddr2 = 0;

        #2;
        $display("Read x0: rdata1 = %d, rdata2 = %d",
                 rdata1, rdata2);

        $finish;
    end
endmodule