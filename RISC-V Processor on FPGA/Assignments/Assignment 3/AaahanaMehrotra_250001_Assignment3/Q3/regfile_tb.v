`timescale 1ns/1ps

module regfile_tb;
    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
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

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 1'b0; waddr = 5'd0; wdata = 32'd0;
        raddr1 = 5'd0; raddr2 = 5'd1;

        // Attempt write to x0 (must stay 0)
        #2;
        we = 1'b1; waddr = 5'd0; wdata = 32'hDEAD_BEEF;
        @(posedge clk);
        #1;
        we = 1'b0;
        raddr1 = 5'd0;

        // Write x1 while we=0 between edges (must not commit)
        waddr = 5'd1; wdata = 32'h1111_1111;
        #3;

        // Write x1 on rising edge, then x2 on next rising edge
        we = 1'b1; waddr = 5'd1; wdata = 32'hAAAA_0001;
        @(posedge clk);
        #1;
        waddr = 5'd2; wdata = 32'hBBBB_0002;
        @(posedge clk);
        #1;
        we = 1'b0;

        // Simultaneous combinational reads from both ports
        raddr1 = 5'd1; raddr2 = 5'd2;
        #5;

        $finish;
    end
endmodule