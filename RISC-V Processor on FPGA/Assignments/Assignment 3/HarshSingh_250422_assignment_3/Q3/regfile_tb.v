`timescale 1ns/1ps

module regfile_tb;
    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    integer errors = 0;

    // Instantiate the Device Under Test (DUT)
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
    always #5 clk = ~clk;

    // Reusable self-checking task for both read ports
    task check_ports;
        input [31:0]  exp1;
        input [31:0]  exp2;
        input [255:0] label;
        begin
            if (rdata1 !== exp1 || rdata2 !== exp2) begin
                $display("FAIL | %s | got rdata1=%h rdata2=%h | exp rdata1=%h rdata2=%h",
                         label, rdata1, rdata2, exp1, exp2);
                errors = errors + 1;
            end else begin
                $display("PASS | %s | rdata1=%h rdata2=%h",
                         label, rdata1, rdata2);
            end
        end
    endtask

    initial begin
        // Setup VCD dump for GTKWave
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        $display("---- Starting Register File Testbench ----");

        // 1. Initialize all signals
        clk    = 1'b0;
        we     = 1'b0;
        raddr1 = 5'd0;
        raddr2 = 5'd1;
        waddr  = 5'd0;
        wdata  = 32'd0;
        #1;
        check_ports(32'd0, 32'd0, "Init x0=0, x1=0");

        // 2. Write to x1: verify write does NOT happen before posedge clk
        we     = 1'b1;
        waddr  = 5'd1;
        wdata  = 32'hAAAA_1111;
        raddr1 = 5'd1;
        #1; // Still clk=0 (before first posedge at 5 ns)
        check_ports(32'd0, 32'd0, "Before posedge (no write)");

        @(posedge clk); #1; // t=6 ns
        check_ports(32'hAAAA_1111, 32'hAAAA_1111, "Write x1 on posedge");

        // 3. Verify falling edge does NOT write even when we=1
        wdata = 32'hDEAD_BEEF;
        @(negedge clk); #1; // t=11 ns
        check_ports(32'hAAAA_1111, 32'hAAAA_1111, "On negedge (no write)");

        @(posedge clk); #1; // t=16 ns
        check_ports(32'hDEAD_BEEF, 32'hDEAD_BEEF, "Overwrite x1 on posedge");

        // 4. Write to x2 and test both combinational read ports (no clock edge needed)
        waddr = 5'd2;
        wdata = 32'h1234_5678;
        @(posedge clk); #1; // t=26 ns

        raddr1 = 5'd1;
        raddr2 = 5'd2;
        #1; // Combinational read: no clock edge
        check_ports(32'hDEAD_BEEF, 32'h1234_5678, "Comb read x1, x2");

        // Swap read addresses -> verify both ports update immediately without a clock edge
        raddr1 = 5'd2;
        raddr2 = 5'd1;
        #1;
        check_ports(32'h1234_5678, 32'hDEAD_BEEF, "Comb read swapped x2, x1");

        // 5. Verify write enable (we=0 blocks writes)
        we    = 1'b0;
        waddr = 5'd1;
        wdata = 32'h9999_9999;
        @(posedge clk); #1; // t=36 ns
        check_ports(32'h1234_5678, 32'hDEAD_BEEF, "we=0 blocks overwrite x1");

        waddr  = 5'd5;
        wdata  = 32'h5555_5555;
        raddr1 = 5'd5;
        @(posedge clk); #1; // t=46 ns
        check_ports(32'd0, 32'hDEAD_BEEF, "we=0 blocks write x5");

        // 6. Attempt write to x0 with we=1 -> must remain 0
        we     = 1'b1;
        waddr  = 5'd0;
        wdata  = 32'hFFFF_FFFF;
        raddr1 = 5'd0;
        raddr2 = 5'd0;
        @(posedge clk); #1; // t=56 ns
        check_ports(32'd0, 32'd0, "Write x0 stays 0");
        if (dut.regs[0] !== 32'd0) begin
            $display("FAIL | dut.regs[0] modified: %h", dut.regs[0]);
            errors = errors + 1;
        end else begin
            $display("PASS | dut.regs[0] internal check = %h", dut.regs[0]);
        end

        // 7. Write to highest register x31 and read alongside x0
        waddr  = 5'd31;
        wdata  = 32'hCAFE_BABE;
        raddr1 = 5'd31;
        raddr2 = 5'd0;
        @(posedge clk); #1; // t=66 ns
        check_ports(32'hCAFE_BABE, 32'd0, "Write x31, read x31 & x0");

        // Leave clean tail for GTKWave screenshot
        we = 1'b0;
        #10;

        $display("---- Done: %0d error(s) ----", errors);
        $finish;
    end
endmodule
