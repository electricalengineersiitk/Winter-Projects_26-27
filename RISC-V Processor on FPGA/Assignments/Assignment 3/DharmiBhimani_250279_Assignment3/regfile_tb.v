`timescale 1ns/1ps

module regfile_tb;
    reg         clk, we;
    reg  [4:0]  raddr1, raddr2, waddr;
    reg  [31:0] wdata;
    wire [31:0] rdata1, rdata2;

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

    // 10ns clock period (rising edge at t = 5, 15, 25, ...)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Initialize
        we = 0; raddr1 = 5'd0; raddr2 = 5'd0; waddr = 5'd0; wdata = 32'd0;
        #2;

        // 1. Write 0xAAAA_1111 to x1 (rising edge at t=5)
        we = 1; waddr = 5'd1; wdata = 32'hAAAA_1111;
        raddr1 = 5'd1; raddr2 = 5'd2;
        #10; // t=12

        // 2. Write 0xBBBB_2222 to x2 (rising edge at t=15)
        we = 1; waddr = 5'd2; wdata = 32'hBBBB_2222;
        #10; // t=22

        // 3. Test write enable = 0 (try overwriting x1 -> should NOT change)
        we = 0; waddr = 5'd1; wdata = 32'hDEAD_BEEF;
        #10; // t=32

        // 4. Test combinational read ports (swap raddr1/raddr2 without waiting for clk)
        raddr1 = 5'd2; raddr2 = 5'd1;
        #3;  // t=35 (notice immediate update before/at edge)
        #7;  // t=42

        // 5. Attempt to write to x0 -> must remain 0
        we = 1; waddr = 5'd0; wdata = 32'hFFFF_FFFF;
        raddr1 = 5'd0;
        #10; // t=52

        we = 0;
        #10;
        $finish;
    end
endmodule