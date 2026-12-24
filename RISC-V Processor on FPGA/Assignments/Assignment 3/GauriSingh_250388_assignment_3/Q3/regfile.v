// Q3: Register file I copied from the Class slide
// 32 registers, each 32 bits wide; two read ports and one write port.
module regfile (
    input clk, we,                // Clock and write enable.
    input [4:0] raddr1, raddr2, waddr, 
    input [31:0] wdata,           // Data to WRITE into a register.
    output [31:0] rdata1, rdata2  // Data from the two read ports.
);

    reg [31:0] rgfile [0:31]; // Array of 32 registers, each 32 bits wide.
    integer i;            
    // Initialize every register to zero at the beginning of simulation.
    initial for (i = 0; i < 32; i = i + 1)  rgfile[i] = 32'b0;

    // Combinational, so changing an addr changes its read data, w/o waiting for a clock edge.
    // x0 is hardwired to zero
    assign rdata1 = (raddr1 == 5'd0) ? 32'b0 : rgfile[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'b0 : rgfile[raddr2];

    // Sequential write: triggered only when clk goes from 0 to 1.
    always @(posedge clk)
        if (we && waddr != 5'd0) //i.e.,only when enabled AND the destn is not reg x0.

            // <= is assign operator for clocked logic
            rgfile[waddr] <= wdata;

endmodule
