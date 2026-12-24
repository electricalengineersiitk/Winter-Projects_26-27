`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;

    wire [31:0] rdata1, rdata2;

    integer errors;

    // Instantiate register file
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

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        errors = 0;

        // Initialize inputs
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        #2;

        $display("------------------------------------");
        $display("REGISTER FILE TESTBENCH");
        $display("------------------------------------");

        // TEST 1: Write data into x1
        @(negedge clk);

        we = 1;
        waddr = 5'd1;
        wdata = 32'h12345678;
        raddr1 = 5'd1;

        // Check before rising edge
        #1;
        $display("TEST 1 - Before rising edge: %h", rdata1);

        if (rdata1 !== 32'h00000000) begin
            $display("FAIL: Data changed before rising edge");
            errors = errors + 1;
        end

        // Wait for rising edge
        @(posedge clk);
        #1;

        $display("TEST 1 - After rising edge: %h", rdata1);

        if (rdata1 !== 32'h12345678) begin
            $display("FAIL: x1 write failed");
            errors = errors + 1;
        end
        else
            $display("PASS: x1 written successfully");


        // TEST 2: Write data into x2
        @(negedge clk);

        waddr = 5'd2;
        wdata = 32'hABCDEF12;

        @(posedge clk);
        #1;

        if (dut.regs[2] !== 32'hABCDEF12) begin
            $display("FAIL: x2 write failed");
            errors = errors + 1;
        end
        else
            $display("PASS: x2 written successfully");


        // TEST 3: Read x1 and x2 simultaneously
        we = 0;
        raddr1 = 5'd1;
        raddr2 = 5'd2;

        #1;

        $display("TEST 3 - Read x1: %h", rdata1);
        $display("TEST 3 - Read x2: %h", rdata2);

        if (rdata1 !== 32'h12345678 ||
            rdata2 !== 32'hABCDEF12) begin
            $display("FAIL: Dual read operation");
            errors = errors + 1;
        end
        else
            $display("PASS: Both read ports working");


        // TEST 4: Change read addresses without clock
        raddr1 = 5'd2;
        raddr2 = 5'd1;

        #1;

        $display("TEST 4 - Changed addresses: %h, %h",
                 rdata1, rdata2);

        if (rdata1 !== 32'hABCDEF12 ||
            rdata2 !== 32'h12345678) begin
            $display("FAIL: Combinational read");
            errors = errors + 1;
        end
        else
            $display("PASS: Combinational reads working");


        // TEST 5: Write enable disabled
        @(negedge clk);

        we = 0;
        waddr = 5'd1;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        raddr1 = 5'd1;

        #1;

        $display("TEST 5 - x1 with we=0: %h", rdata1);

        if (rdata1 !== 32'h12345678) begin
            $display("FAIL: Write enable not working");
            errors = errors + 1;
        end
        else
            $display("PASS: Write enable working");


        // TEST 6: Attempt to write into x0
        @(negedge clk);

        we = 1;
        waddr = 5'd0;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;

        we = 0;
        raddr1 = 5'd0;

        #1;

        $display("TEST 6 - Read x0: %h", rdata1);

        if (rdata1 !== 32'h00000000) begin
            $display("FAIL: x0 is not zero");
            errors = errors + 1;
        end
        else
            $display("PASS: x0 remains zero");


        // Final result
        #10;

        $display("------------------------------------");

        if (errors == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("TESTS FAILED: %0d errors", errors);

        $display("------------------------------------");

        $finish;

    end

endmodule