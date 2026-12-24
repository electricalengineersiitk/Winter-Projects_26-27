`timescale 1ns/1ps

module regfile_tb;
//// a Verilog testbench to verify writing and reading registers, 
//both combinational read ports, write enable, and writes only on the rising edge of the clock. 
//Attempt a write to x0 and verify that it remains zero

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr; //inputs
    reg [31:0] wdata; //input data (the data value to be WRITTEN into an address)
    wire [31:0] rdata1, rdata2; //outputs value obtained from port 1 nd 2

    regfile inst (.clk(clk), .we(we),
        .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
        .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2)
    );

    initial clk = 0;
    always #20 clk = ~clk; //i am toggling the clock every 20 ns, so T= 40 ns.


    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Print changes in inputs and outputs:
        $monitor("t=%0t clk=%b we=%b waddr=%d wdata=%d raddr1=%d rdata1=%d raddr2=%d rdata2=%d",
                 $time, clk, we, waddr, wdata, raddr1, rdata1, raddr2, rdata2);

        // t = 0 ns: request a write of 10 to x1.
        we = 1; waddr = 5'd1; wdata = 32'd10;
        raddr1 = 5'd1; raddr2 = 5'd0;

        #12;    // t = 12 ns: no rising edge yet, so x1 is still 0.
        $display("Before rising edge: x1=%d (expected 0)", rdata1);
       #9; // t = 21 ns now, so rising edge at t=20 has written 10 to x1.
        $display("After rising edge: x1=%d (expected 10)", rdata1);

        //at same instant (21 ns) now requesting a write of 20 to x2.
        waddr = 5'd2; wdata = 32'd20;
        raddr2 = 5'd2;
        #22; // 43 ns, there's falling edge at t=40 but it would NOT write anything.
        $display("After falling edge: x2=%d (expected 0)", rdata2);

        #25; //now t = 68 ns so rising edge at t=60 has written 20 to x2.
        $display("Both ports: x1=%d x2=%d (expected 10, 20)",rdata1, rdata2);

        // Swap the read addresses, without a rising edge.
        raddr1 = 5'd2; raddr2 = 5'd1;
        #4; // t = 72 ns: wait for combinational outputs to settle.
        $display("Swapped ports: x2=%d x1=%d (expected 20, 10)", rdata1, rdata2);

        $display("Now disabling writing and trying to overwrite x1 with 99.");
        we = 0; waddr = 5'd1; wdata = 32'd99;
        #29; // t = 101 ns.. rising edge was at 100ns
        $display("Write disabled: x1=%d (expected 10)", rdata2);

        we = 1; waddr = 5'd0; wdata = 32'd999; // Enable writes and attempt to store 999 into x0.
        raddr1 = 5'd0; raddr2 = 5'd0;
        #40; // t = 141 ns, after rising edge at t=140ns.
        $display("x0 write attempted: port1=%d port2=%d (expected 0, 0)", rdata1, rdata2);

        // End without requesting any additional writes.
        we = 0;
        $finish;
    end
endmodule
