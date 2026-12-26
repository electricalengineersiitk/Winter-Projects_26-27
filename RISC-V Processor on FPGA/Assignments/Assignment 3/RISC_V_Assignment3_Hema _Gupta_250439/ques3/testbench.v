// Code your testbench here
// or browse Examples

module regfile (
    input clk,
    input we,
    input [4:0] raddr1, raddr2, waddr,
    input [31:0] wdata,
    output [31:0] rdata1, rdata2
);

    reg [31:0] registers [0:31];

    
    always @(posedge clk) begin
        if (we && waddr != 5'd0)
            registers[waddr] <= wdata;
    end

    assign rdata1 = (raddr1 == 5'd0) ? 32'd0 : registers[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'd0 : registers[raddr2];

endmodule
