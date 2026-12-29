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

        we = 1'b0; waddr = 5'd0; wdata = 32'd0; raddr1 = 5'd0; raddr2 = 5'd0; #10;
        @(negedge clk); we = 1'b1; waddr = 5'd1; wdata = 32'hAAAAAAAA;
        @(posedge clk); #1; raddr1 = 5'd1;
        @(negedge clk); we = 1'b0; waddr = 5'd2; wdata = 32'hBBBBBBBB; 
        @(posedge clk); #1; raddr2 = 5'd2;
        @(negedge clk); we = 1'b1; waddr = 5'd2; wdata = 32'hBBBBBBBB; 
        @(posedge clk); #1; we = 1'b0; raddr1 = 5'd1; raddr2 = 5'd2; 
        @(negedge clk); we = 1'b1; waddr = 5'd0; wdata = 32'hFFFFFFFF; 
        @(posedge clk); #1; we = 1'b0; raddr1 = 5'd0;

        $finish;
    end
endmodule