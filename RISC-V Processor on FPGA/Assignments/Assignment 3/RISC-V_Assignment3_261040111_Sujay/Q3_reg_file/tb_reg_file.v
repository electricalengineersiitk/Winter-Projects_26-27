`timescale 1ns / 1ps

module regfile_tb;

    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer log_file;
    integer err_count;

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

    // 10 ns clock (rising edges at 5 ns, 15 ns, 25 ns, ...)
    initial clk = 0;
    always #5 clk = ~clk;

    task automatic verify (
        input [31:0]  exp1,
        input [31:0]  exp2,
        input [159:0] test_name
    );
        begin
            #1; // Let combinational outputs settle
            if (rdata1 !== exp1 || rdata2 !== exp2) begin
                $display("FAIL | %0s | time=%0t | r1=%h (exp %h) | r2=%h (exp %h)",
                         test_name, $time, rdata1, exp1, rdata2, exp2);
                $fdisplay(log_file, "FAIL | %0s | time=%0t | r1=%h (exp %h) | r2=%h (exp %h)",
                          test_name, $time, rdata1, exp1, rdata2, exp2);
                err_count = err_count + 1;
            end else begin
                $display("PASS | %0s | time=%0t | r1=%h | r2=%h",
                         test_name, $time, rdata1, rdata2);
                $fdisplay(log_file, "PASS | %0s | time=%0t | r1=%h | r2=%h",
                          test_name, $time, rdata1, rdata2);
            end
        end
    endtask

    initial begin
        err_count = 0;
        we        = 1'b0;
        raddr1    = 5'd0;
        raddr2    = 5'd0;
        waddr     = 5'd0;
        wdata     = 32'd0;

        // VCD waveform dump
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Open log file
        log_file = $fopen("regfile.log", "w");
        if (log_file == 0) begin
            $display("Error opening regfile.log");
            $finish;
        end

        $fdisplay(log_file, "--- Register File Simulation Log ---");

        // 1. Check initial x0 value
        verify(32'd0, 32'd0, "Initial x0");

        // 2. Write to x5 and x10 on rising clock edges
        @(negedge clk);
        we    = 1'b1;
        waddr = 5'd5;
        wdata = 32'h1234_5678;
        @(posedge clk);

        @(negedge clk);
        waddr = 5'd10;
        wdata = 32'hABCD_EF01;
        @(posedge clk);

        @(negedge clk);
        we = 1'b0;

        // 3. Read x5 and x10 on both ports
        raddr1 = 5'd5;
        raddr2 = 5'd10;
        verify(32'h1234_5678, 32'hABCD_EF01, "Read x5 and x10");

        // 4. Combinational read check (swap addresses with no clock edge)
        raddr1 = 5'd10;
        raddr2 = 5'd5;
        verify(32'hABCD_EF01, 32'h1234_5678, "Combinational swap");

        // 5. Write enable check (we = 0 must ignore write on posedge clk)
        @(negedge clk);
        we     = 1'b0;
        waddr  = 5'd5;
        wdata  = 32'h9999_9999;
        raddr1 = 5'd5;
        @(posedge clk);
        verify(32'h1234_5678, 32'h1234_5678, "Write disabled (we=0)");

        // 6. Rising-edge-only write check (ensure x7 does NOT update before posedge clk)
        @(negedge clk);
        we     = 1'b1;
        waddr  = 5'd7;
        wdata  = 32'h55AA_55AA;
        raddr1 = 5'd7;
        #2; // Still before rising edge
        if (rdata1 === 32'h55AA_55AA) begin
            $display("FAIL | Updated before rising clock edge!");
            $fdisplay(log_file, "FAIL | Updated before rising clock edge!");
            err_count = err_count + 1;
        end
        @(posedge clk); // Rising edge occurs here
        verify(32'h55AA_55AA, 32'h1234_5678, "Write on posedge clk");

        // 7. Attempt to write to x0 and confirm it remains zero
        @(negedge clk);
        we     = 1'b1;
        waddr  = 5'd0;
        wdata  = 32'hFFFF_FFFF;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        @(posedge clk);
        verify(32'd0, 32'd0, "Write x0 stays zero");

        @(negedge clk);
        we = 1'b0;

        $fdisplay(log_file, "------------------------------------");
        if (err_count == 0) begin
            $display("ALL TESTS PASSED");
            $fdisplay(log_file, "ALL TESTS PASSED");
        end else begin
            $display("TOTAL ERRORS: %0d", err_count);
            $fdisplay(log_file, "TOTAL ERRORS: %0d", err_count);
        end

        $fclose(log_file);
        $dumpflush;
        $finish;
    end

endmodule
