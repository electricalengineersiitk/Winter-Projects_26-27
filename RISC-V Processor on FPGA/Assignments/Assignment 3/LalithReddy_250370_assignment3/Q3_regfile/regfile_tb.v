`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    // helper signals that only exist to make the waveform readable
    reg [31:0] test_name;       // label of the check being made (ASCII in GTKWave)
    integer errors;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // clock: period 10 ns, rising edges at 5, 15, 25, ... ns
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        errors = 0;
        we = 0; waddr = 0; wdata = 0; raddr1 = 5'd1; raddr2 = 5'd2;

        // ---- 1. Registers start at zero ----
        test_name = "INIT";
        raddr1 = 5'd5; raddr2 = 5'd6; #1;
        if (rdata1 !== 32'h0 || rdata2 !== 32'h0) begin errors = errors + 1; $display("FAIL INIT: x5=%h x6=%h", rdata1, rdata2); end
        else $display("PASS INIT: x5 and x6 start at 0");

        // ---- 2. Write x1, read it back on read port 1 ----
        @(negedge clk);
        test_name = "WR1 ";
        raddr1 = 5'd1; we = 1; waddr = 5'd1; wdata = 32'hDEADBEEF; #1;
        // we=1 and data are ready, but no rising edge yet -> must NOT be written
        if (rdata1 !== 32'h0) begin errors = errors + 1; $display("FAIL WR1: x1 changed before the clock edge (%h)", rdata1); end
        else $display("PASS WR1: x1 still 0 before the rising edge");
        @(posedge clk); #1;
        if (rdata1 !== 32'hDEADBEEF) begin errors = errors + 1; $display("FAIL WR1: x1=%h (expected DEADBEEF)", rdata1); end
        else $display("PASS WR1: x1=%h after the rising edge", rdata1);

        // ---- 3. Write x2, then read x1 and x2 together on both ports ----
        @(negedge clk);
        test_name = "WR2 ";
        waddr = 5'd2; wdata = 32'hCAFEF00D; raddr1 = 5'd1; raddr2 = 5'd2;
        @(posedge clk); #1;
        if (rdata1 !== 32'hDEADBEEF || rdata2 !== 32'hCAFEF00D) begin errors = errors + 1; $display("FAIL 2PORT: rdata1=%h rdata2=%h", rdata1, rdata2); end
        else $display("PASS 2PORT: rdata1=%h rdata2=%h read at the same time", rdata1, rdata2);

        // ---- 4. Read ports are combinational: change address, no clock edge needed ----
        @(negedge clk);
        test_name = "COMB";
        we = 0;                              // nothing is being written
        raddr1 = 5'd2; raddr2 = 5'd1; #1;    // swap the two addresses
        if (rdata1 !== 32'hCAFEF00D || rdata2 !== 32'hDEADBEEF) begin errors = errors + 1; $display("FAIL COMB: rdata1=%h rdata2=%h", rdata1, rdata2); end
        else $display("PASS COMB: outputs followed the address change with no clock edge (rdata1=%h rdata2=%h)", rdata1, rdata2);

        // ---- 5. Write enable low: clock edge must not write ----
        test_name = "WE=0";
        waddr = 5'd1; wdata = 32'h11111111; we = 0;
        raddr1 = 5'd1;
        @(posedge clk); #1;
        if (rdata1 !== 32'hDEADBEEF) begin errors = errors + 1; $display("FAIL WE=0: x1 changed to %h", rdata1); end
        else $display("PASS WE=0: x1 unchanged (%h) when we=0", rdata1);

        // ---- 6. Writes happen only on the rising edge (not on the level, not on the falling edge) ----
        @(posedge clk); #1;
        test_name = "EDGE";
        raddr1 = 5'd3; we = 1; waddr = 5'd3; wdata = 32'h12345678;   // set just after a rising edge
        @(negedge clk); #1;                                          // falling edge has passed
        if (rdata1 !== 32'h0) begin errors = errors + 1; $display("FAIL EDGE: x3 written without a rising edge (%h)", rdata1); end
        else $display("PASS EDGE: x3 still 0 after the falling edge");
        @(posedge clk); #1;                                          // next rising edge
        if (rdata1 !== 32'h12345678) begin errors = errors + 1; $display("FAIL EDGE: x3=%h (expected 12345678)", rdata1); end
        else $display("PASS EDGE: x3=%h written at the rising edge", rdata1);

        // ---- 7. Only the value present AT the rising edge is stored ----
        @(posedge clk); #1;
        test_name = "LATE";
        raddr1 = 5'd4; we = 1; waddr = 5'd4; wdata = 32'hAAAAAAAA;   // wrong value first
        @(negedge clk); #1;
        wdata = 32'h55555555;                                        // correct value before the edge
        @(posedge clk); #1;
        if (rdata1 !== 32'h55555555) begin errors = errors + 1; $display("FAIL LATE: x4=%h (expected 55555555)", rdata1); end
        else $display("PASS LATE: x4=%h (value at the edge was stored)", rdata1);

        // ---- 8. Attempt to write x0: it must stay zero ----
        @(negedge clk);
        test_name = "X0  ";
        raddr1 = 5'd0; raddr2 = 5'd0; we = 1; waddr = 5'd0; wdata = 32'hFFFFFFFF;
        @(posedge clk); #1;
        if (rdata1 !== 32'h0 || rdata2 !== 32'h0) begin errors = errors + 1; $display("FAIL X0: x0 read %h / %h", rdata1, rdata2); end
        else $display("PASS X0: write to x0 ignored, x0 reads %h", rdata1);

        // ---- 9. Other registers still keep their values ----
        @(negedge clk);
        test_name = "KEEP";
        we = 0; raddr1 = 5'd1; raddr2 = 5'd2; #1;
        if (rdata1 !== 32'hDEADBEEF || rdata2 !== 32'hCAFEF00D) begin errors = errors + 1; $display("FAIL KEEP: x1=%h x2=%h", rdata1, rdata2); end
        else $display("PASS KEEP: x1=%h x2=%h still hold their values", rdata1, rdata2);

        #5;
        if (errors == 0) $display("ALL REGFILE TESTS PASSED");
        else             $display("%0d REGFILE TEST(S) FAILED", errors);
        $finish;
    end
endmodule
