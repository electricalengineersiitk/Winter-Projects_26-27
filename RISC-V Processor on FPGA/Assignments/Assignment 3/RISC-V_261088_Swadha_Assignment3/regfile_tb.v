`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

// TODO: Generate clock, apply test cases and dump waveforms

    wire [31:0] x0_value = dut.regs[0];   // internal x0

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;

        // Write x1, read port 1
        @(negedge clk);
        we = 1; waddr = 5'd1; wdata = 32'hAAAA0001; raddr1 = 5'd1;

        // Write x2, read port 2
        @(negedge clk);
        waddr = 5'd2; wdata = 32'h12345678; raddr2 = 5'd2;

        // Write x31
        @(negedge clk);
        waddr = 5'd31; wdata = 32'hDEADBEEF;

        // Both read ports
        @(negedge clk);
        we = 0; raddr1 = 5'd31; raddr2 = 5'd1;

        // Combinational read
        #2;
        raddr1 = 5'd2; raddr2 = 5'd31;

        // we = 0, no write
        @(negedge clk);
        we = 0; waddr = 5'd1; wdata = 32'hFFFFFFFF; raddr1 = 5'd1;

        // Write only on rising edge
        @(posedge clk); #1;
        we = 1; waddr = 5'd3; wdata = 32'h33333333; raddr1 = 5'd3;
        @(posedge clk);

        // Write to x0
        @(negedge clk);
        we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF; raddr1 = 5'd0; raddr2 = 5'd3;

        @(negedge clk);
        we = 0;

        #10;
        $finish;
    end

endmodule