module regfile_tb;
  reg clk, we;
  reg [4:0] raddr1, raddr2, waddr;
  reg [31:0] wdata;
  wire [31:0] rdata1, rdata2;
  regfile dut (.clk(clk), .we(we),
    .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
    .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

  initial clk = 0;
  always #5 clk = ~clk;

  task chk(input [255:0] name, input [31:0] got, exp);
    begin
      if (got === exp) $display("PASS %0s: %h", name, got);
      else $display("FAIL %0s: got %h exp %h", name, got, exp);
    end
  endtask

  initial begin
    $dumpfile("regfile.vcd"); $dumpvars(0, regfile_tb);
    we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;

    // 1. Write x1 and x2, then read both ports together
    @(negedge clk); we = 1; waddr = 5'd1; wdata = 32'hDEADBEEF;
    @(negedge clk); waddr = 5'd2; wdata = 32'h12345678;
    @(negedge clk); we = 0;
    raddr1 = 5'd1; raddr2 = 5'd2; #1;
    chk("read x1 port1", rdata1, 32'hDEADBEEF);
    chk("read x2 port2", rdata2, 32'h12345678);

    // 2. Reads are combinational: change address, no clock edge needed
    raddr1 = 5'd2; raddr2 = 5'd1; #1;
    chk("swap port1=x2", rdata1, 32'h12345678);
    chk("swap port2=x1", rdata2, 32'hDEADBEEF);

    // 3. Write enable = 0: write must not happen
    @(negedge clk); we = 0; waddr = 5'd3; wdata = 32'hAAAAAAAA; raddr1 = 5'd3;
    @(posedge clk); #1;
    chk("we=0 no write x3", rdata1, 32'h0);

    // 4. Write only on rising edge
    @(negedge clk); we = 1; waddr = 5'd4; wdata = 32'hCAFEF00D; raddr1 = 5'd4;
    #2; chk("before posedge x4", rdata1, 32'h0);   // not written yet
    @(posedge clk); #1;
    chk("after posedge x4", rdata1, 32'hCAFEF00D);
    @(negedge clk); #1;
    chk("held at negedge x4", rdata1, 32'hCAFEF00D);

    // 5. Write to x0 is ignored
    @(negedge clk); we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF; raddr1 = 5'd0; raddr2 = 5'd0;
    @(posedge clk); #1;
    chk("x0 port1", rdata1, 32'h0);
    chk("x0 port2", rdata2, 32'h0);

    we = 0; #10 $finish;
  end
endmodule