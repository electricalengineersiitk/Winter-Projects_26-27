`timescale 1ns/1ps

// Register file from the Class 3 slides ("Register file in Verilog").
//  * Reads: assign, no clock. Address 0 returns 0.
//  * Write: clocked, with <=, and skipped for x0.
//  * Initial block sets every register to 0 so simulation never shows X.

module regfile (
  input         clk, we,
  input  [4:0]  raddr1, raddr2, waddr,
  input  [31:0] wdata,
  output [31:0] rdata1, rdata2
);
  reg [31:0] regs [0:31];
  integer i;
  initial for (i = 0; i < 32; i = i + 1) regs[i] = 32'b0;

  assign rdata1 = (raddr1 == 5'd0) ? 32'b0 : regs[raddr1];
  assign rdata2 = (raddr2 == 5'd0) ? 32'b0 : regs[raddr2];

  always @(posedge clk)
    if (we && waddr != 5'd0)
      regs[waddr] <= wdata;
endmodule
