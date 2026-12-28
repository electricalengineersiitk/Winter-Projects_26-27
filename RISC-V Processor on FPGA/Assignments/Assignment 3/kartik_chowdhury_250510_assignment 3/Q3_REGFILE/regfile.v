module regfile (
    input         clk, we,
    input [4:0]   raddr1, raddr2, waddr,
    input [31:0]  wdata,
    output [31:0] rdata1, rdata2
);

    reg [31:0] regs [0:31];
    integer i;

    // Initialize all 32 registers to zero
    initial
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'b0;

    // Combinational read port 1
    assign rdata1 = (raddr1 == 5'd0) ? 32'b0 : regs[raddr1];

    // Combinational read port 2
    assign rdata2 = (raddr2 == 5'd0) ? 32'b0 : regs[raddr2];

    // Synchronous write operation
    always @(posedge clk)
        if (we && waddr != 5'd0)
            regs[waddr] <= wdata;

endmodule