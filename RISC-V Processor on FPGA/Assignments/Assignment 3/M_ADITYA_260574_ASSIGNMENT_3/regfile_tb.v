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

  integer errors;

  task check(input [31:0] got, input [31:0] exp, input [8*28-1:0] name);
    begin
      if (got !== exp) begin
        $display("FAIL %0s got=%h exp=%h", name, got, exp);
        errors = errors + 1;
      end else
        $display("PASS %0s value=%h", name, got);
    end
  endtask

  initial begin
    $dumpfile("regfile.vcd");
    $dumpvars(0, regfile_tb);
    errors = 0;
    we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
    @(negedge clk);

    // T1: write x5, read it back on port 1
    we = 1; waddr = 5; wdata = 32'hDEADBEEF;
    @(negedge clk);
    we = 0; raddr1 = 5; #1;
    check(rdata1, 32'hDEADBEEF, "T1 write/read x5");

    // T2: write x6, read both ports at once
    we = 1; waddr = 6; wdata = 32'h12345678;
    @(negedge clk);
    we = 0; raddr1 = 5; raddr2 = 6; #1;
    check(rdata1, 32'hDEADBEEF, "T2 port1 reads x5");
    check(rdata2, 32'h12345678, "T2 port2 reads x6");

    // T3: reads are combinational (no clock edge needed)
    raddr1 = 6; raddr2 = 5; #1;
    check(rdata1, 32'h12345678, "T3 port1 now x6");
    check(rdata2, 32'hDEADBEEF, "T3 port2 now x5");

    // T4: write enable low must not write
    we = 1; waddr = 7; wdata = 32'h11111111;
    @(negedge clk);
    we = 0; waddr = 7; wdata = 32'hFFFFFFFF;
    @(negedge clk);
    raddr1 = 7; #1;
    check(rdata1, 32'h11111111, "T4 we=0 keeps x7");

    // T5: write happens only on the rising edge
    we = 1; waddr = 8; wdata = 32'h01010101;
    @(negedge clk);
    we = 1; waddr = 8; wdata = 32'hAAAA5555;
    raddr1 = 8; #1;
    check(rdata1, 32'h01010101, "T5 no write before posedge");
    @(posedge clk); #1;
    check(rdata1, 32'hAAAA5555, "T5 written after posedge");
    wdata = 32'h5A5A5A5A; #1;
    check(rdata1, 32'hAAAA5555, "T5 level change no write");
    @(negedge clk);
    we = 0;

    // T6: x0 stays zero
    we = 1; waddr = 0; wdata = 32'hFFFFFFFF;
    @(negedge clk);
    we = 0; raddr1 = 0; raddr2 = 0; #1;
    check(rdata1, 32'h0, "T6 x0 port1 is zero");
    check(rdata2, 32'h0, "T6 x0 port2 is zero");

    if (errors == 0) $display("ALL TESTS PASSED");
    else $display("%0d TEST(S) FAILED", errors);
    #10 $finish;
  end
endmodule