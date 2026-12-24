// Simple 32 x 32 register file compatible with the Assignment 3 starter ports.
// Register x0 is hardwired to zero. Writes occur on the rising clock edge.
module regfile (
    input clk,
    input we,
    input [4:0] raddr1,
    input [4:0] raddr2,
    input [4:0] waddr,
    input [31:0] wdata,
    output [31:0] rdata1,
    output [31:0] rdata2
);
    reg [31:0] registers [0:31];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1)
            registers[i] = 32'd0;
    end

    always @(posedge clk) begin
        if (we && (waddr != 5'd0))
            registers[waddr] <= wdata;
        registers[0] <= 32'd0;
    end

    assign rdata1 = (raddr1 == 5'd0) ? 32'd0 : registers[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'd0 : registers[raddr2];
endmodule
