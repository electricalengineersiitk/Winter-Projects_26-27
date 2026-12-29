`timescale 1ns/1ns

module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    regfile dut (.clk(clk), .we(we),
                .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    always #5 clk = ~clk;
    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        clk = 1; // pulse at every multiple of 10.

        #5;
        we = 1; waddr = 5'd1; wdata = 32'd10; raddr1 = 5'd1; raddr2 = 5'd2;

        #10;
        we = 1; waddr = 5'd2; wdata = 32'd123; raddr1 = 5'd1; raddr2 = 5'd2;

        #10;
        we = 0; waddr = 5'd1; wdata = 32'd1234; raddr1 = 5'd1; raddr2 = 5'd2;

        #10;
        we = 1; waddr = 5'd0; wdata = 32'd123; raddr1 = 5'd1; raddr2 = 5'd2;

        #10;
        we = 0; waddr = 5'd0; wdata = 32'd123; raddr1 = 5'd0; raddr2 = 5'd1;
        #10;
        $finish;
    end
    // TODO: Generate clock, apply test cases and dump waveforms
endmodule