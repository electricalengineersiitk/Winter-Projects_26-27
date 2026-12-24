
`timescale 1ns/1ps

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;

    wire [31:0] rdata1, rdata2;

    regfile uut (
        .clk(clk),
        .we(we),
        .raddr1(raddr1),
        .raddr2(raddr2),
        .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    task check1;
        input [31:0] expected;
        begin
            #1;
            if (rdata1 !== expected)
                $display("FAIL: Read port 1, actual=%h expected=%h",
                         rdata1, expected);
            else
                $display("PASS: Read port 1 = %h", rdata1);
        end
    endtask

    task check2;
        input [31:0] expected;
        begin
            #1;
            if (rdata2 !== expected)
                $display("FAIL: Read port 2, actual=%h expected=%h",
                         rdata2, expected);
            else
                $display("PASS: Read port 2 = %h", rdata2);
        end
    endtask

    initial begin

        clk = 0;
        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        $display("Starting Register File Testbench");

        // Test 1: Initially registers contain zero
        raddr1 = 5;
        raddr2 = 6;
        check1(32'd0);
        check2(32'd0);

        // Test 2: Write to register x5
        we = 1;
        waddr = 5;
        wdata = 32'd100;

        // No write before rising edge
        check1(32'd0);

        // Rising edge
        clk = 1;
        #1;
        check1(32'd100);

        clk = 0;

        // Test 3: Write to register x6
        waddr = 6;
        wdata = 32'd200;
        #5;
        clk = 1;
        #1;
        clk = 0;

        // Test 4: Both read ports work simultaneously
        raddr1 = 5;
        raddr2 = 6;
        check1(32'd100);
        check2(32'd200);

        // Test 5: Write enable disabled
        we = 0;
        waddr = 5;
        wdata = 32'd999;

        #5;
        clk = 1;
        #1;
        check1(32'd100);

        clk = 0;

        // Test 6: Attempt to write to x0
        we = 1;
        waddr = 0;
        wdata = 32'd500;
        #5;
        clk = 1;
        #1;

        raddr1 = 0;
        raddr2 = 5;
        check1(32'd0);
        check2(32'd100);

        clk = 0;

        // Test 7: Verify write occurs on rising edge
        waddr = 7;
        wdata = 32'd300;
        raddr1 = 7;

        // Before rising edge, value must remain zero
        #5;
        check1(32'd0);

        // After rising edge, value must become 300
        clk = 1;
        #1;
        check1(32'd300);

        clk = 0;

        $display("Register File Testbench Completed");

        $finish;

    end

endmodule
