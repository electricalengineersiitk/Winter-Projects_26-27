`timescale 1ns/1ps

module regfile_tb;
    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer errors;

    regfile dut (
        .clk(clk),
        .we(we),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    // 10 ns clock period (rising edges at 5, 15, 25, ... ns)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    task check_reads;
        input [31:0]     exp1;
        input [31:0]     exp2;
        input [8*32-1:0] label;
        begin
            if (rdata1 !== exp1 || rdata2 !== exp2) begin
                $display("[FAIL] t=%0t | %0s | r1(x%0d)=0x%08h (exp 0x%08h), r2(x%0d)=0x%08h (exp 0x%08h)",
                         $time, label, raddr1, rdata1, exp1, raddr2, rdata2, exp2);
                errors = errors + 1;
            end else begin
                $display("[PASS] t=%0t | %0s | r1(x%0d)=0x%08h, r2(x%0d)=0x%08h",
                         $time, label, raddr1, rdata1, raddr2, rdata2);
            end
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        errors = 0;
        we     = 1'b0;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        waddr  = 5'd0;
        wdata  = 32'd0;

        // ------------------------------------------------------------------
        // Test 1: x0 reads as 0 initially on both ports
        // ------------------------------------------------------------------
        #1;
        check_reads(32'h0000_0000, 32'h0000_0000, "Init: x0 reads 0 on both ports");

        // ------------------------------------------------------------------
        // Test 2: Writes occur ONLY on rising clock edge (not level/negedge)
        // ------------------------------------------------------------------
        #1; // t = 2ns, clk = 0
        we     = 1'b1;
        waddr  = 5'd1;
        wdata  = 32'hAAAA_BBBB;
        raddr1 = 5'd1;
        #1; // t = 3ns, still before first posedge clk at 5ns
        if (rdata1 === 32'hAAAA_BBBB) begin
            $display("[FAIL] t=%0t | Write took effect before posedge clk!", $time);
            errors = errors + 1;
        end else begin
            $display("[PASS] t=%0t | No write before posedge clk (x1=0x%08h)", $time, rdata1);
        end

        @(posedge clk); #1; // t = 6ns: write must now be committed
        check_reads(32'hAAAA_BBBB, 32'h0000_0000, "Posedge write to x1");

        @(negedge clk); #1; // t = 11ns: change wdata while clk=0 (we still 1)
        wdata = 32'h1111_2222;
        #1; // t = 12ns: x1 must still hold old value until next posedge
        check_reads(32'hAAAA_BBBB, 32'h0000_0000, "No write at negedge/clk=0");

        @(posedge clk); #1; // t = 16ns: overwrite x1 on rising edge
        check_reads(32'h1111_2222, 32'h0000_0000, "Posedge overwrite x1");

        // ------------------------------------------------------------------
        // Test 3: Write multiple registers (x2, x5, x31)
        // ------------------------------------------------------------------
        @(negedge clk);
        we    = 1'b1;
        waddr = 5'd2;
        wdata = 32'h1234_5678;
        @(posedge clk); #1;

        @(negedge clk);
        waddr = 5'd5;
        wdata = 32'hCAFE_BABE;
        @(posedge clk); #1;

        @(negedge clk);
        waddr = 5'd31;
        wdata = 32'hFEED_FACE;
        @(posedge clk); #1;

        // ------------------------------------------------------------------
        // Test 4: Both combinational read ports update immediately with clk=0
        // ------------------------------------------------------------------
        @(negedge clk); // clk = 0 for the next 5ns
        we     = 1'b0;
        raddr1 = 5'd1;
        raddr2 = 5'd2;
        #1;
        check_reads(32'h1111_2222, 32'h1234_5678, "Comb read: x1 & x2 (clk=0)");

        raddr1 = 5'd5;
        raddr2 = 5'd31;
        #1;
        check_reads(32'hCAFE_BABE, 32'hFEED_FACE, "Comb read: x5 & x31 (clk=0)");

        raddr1 = 5'd2;
        raddr2 = 5'd5;
        #1;
        check_reads(32'h1234_5678, 32'hCAFE_BABE, "Comb read: x2 & x5 (clk=0)");

        // ------------------------------------------------------------------
        // Test 5: Write enable (we = 0) blocks writes across posedge clk
        // ------------------------------------------------------------------
        @(negedge clk);
        we     = 1'b0;
        waddr  = 5'd2;
        wdata  = 32'hBAD0_BAD0;
        raddr1 = 5'd2;
        raddr2 = 5'd31;
        @(posedge clk); #1;
        check_reads(32'h1234_5678, 32'hFEED_FACE, "we=0 blocks write to x2");

        // ------------------------------------------------------------------
        // Test 6: Attempt write to x0 -> must remain 0 on both read ports
        // ------------------------------------------------------------------
        @(negedge clk);
        we     = 1'b1;
        waddr  = 5'd0;
        wdata  = 32'hDEAD_BEEF;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        @(posedge clk); #1;
        check_reads(32'h0000_0000, 32'h0000_0000, "Write to x0 ignored (both)");

        @(negedge clk);
        we     = 1'b0;
        raddr1 = 5'd0;
        raddr2 = 5'd5;
        #1;
        check_reads(32'h0000_0000, 32'hCAFE_BABE, "x0 stays 0 alongside x5");

        #10;
        if (errors == 0)
            $display("\nALL REGFILE TESTS PASSED (0 errors).");
        else
            $display("\nREGFILE TESTBENCH FAILED with %0d error(s).", errors);

        $finish;
    end
endmodule
