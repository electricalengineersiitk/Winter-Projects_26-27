// Assignment 3 - Q3: Register file
// Port names match the starter testbench regfile_tb.v
// Suchir Ravva, 251084
module regfile (
    input             clk, we,
    input      [4:0]  raddr1, raddr2, waddr,
    input      [31:0] wdata,
    output     [31:0] rdata1, rdata2
);
    reg [31:0] regs [0:31];
    integer i;

    // initialise all registers to 0 (simulation)
    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'd0;
    end

    // synchronous write on the rising edge; x0 is never written
    always @(posedge clk) begin
        if (we && (waddr != 5'd0))
            regs[waddr] <= wdata;
    end

    // combinational reads; x0 is hardwired to 0
    assign rdata1 = (raddr1 == 5'd0) ? 32'd0 : regs[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'd0 : regs[raddr2];
endmodule
