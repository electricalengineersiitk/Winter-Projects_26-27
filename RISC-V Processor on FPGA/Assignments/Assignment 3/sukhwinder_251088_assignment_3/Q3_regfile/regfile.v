// Register file (as used in class): 32 x 32-bit, two combinational read ports,
// one synchronous write port, x0 hardwired to zero.
module regfile (
    input         clk,
    input         we,
    input  [4:0]  raddr1, raddr2, waddr,
    input  [31:0] wdata,
    output [31:0] rdata1, rdata2
);
    reg [31:0] regs [0:31];
    integer i;
    initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'd0;

    always @(posedge clk)
        if (we && waddr != 5'd0)
            regs[waddr] <= wdata;

    assign rdata1 = (raddr1 == 5'd0) ? 32'd0 : regs[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'd0 : regs[raddr2];
endmodule
