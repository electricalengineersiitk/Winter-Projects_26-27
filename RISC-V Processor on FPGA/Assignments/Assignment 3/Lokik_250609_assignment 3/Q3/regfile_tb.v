`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer errors = 0, tests = 0, k;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // clock: 10 ns period, starts low
    initial clk = 0;
    always #5 clk = ~clk;

    task expect(input [31:0] g, input [31:0] e, input [8*40-1:0] name);
        begin
            tests = tests + 1;
            if (g !== e) begin
                errors = errors + 1;
                $display("FAIL %0s: got %h expected %h", name, g, e);
            end else
                $display("PASS %0s: %h", name, g);
        end
    endtask

    // writing on the falling edge and checking just after the rising edge
    // avoids races between the testbench and the clock
    // write one register: drive inputs on falling edge, captured at next rising edge
    task write_reg(input [4:0] addr, input [31:0] data);
        begin
            @(negedge clk);
            we = 1; waddr = addr; wdata = data;
            @(posedge clk); #1;
            we = 0;
        end
    endtask

    initial begin
        $dumpfile("regfile_tb.vcd");
        $dumpvars(0, regfile_tb);
        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        #12;

        // 1. basic write and read on port 1
        write_reg(5'd1, 32'hDEADBEEF);
        raddr1 = 5'd1; #1;
        expect(rdata1, 32'hDEADBEEF, "write x1, read port1");

        // 2. basic write and read on port 2
        write_reg(5'd2, 32'hCAFEF00D);
        raddr2 = 5'd2; #1;
        expect(rdata2, 32'hCAFEF00D, "write x2, read port2");

        // 3. both ports at once, different registers
        raddr1 = 5'd1; raddr2 = 5'd2; #1;
        expect(rdata1, 32'hDEADBEEF, "dual read: port1=x1");
        expect(rdata2, 32'hCAFEF00D, "dual read: port2=x2");

        // 4. both ports reading the same register
        raddr1 = 5'd2; raddr2 = 5'd2; #1;
        expect(rdata1, 32'hCAFEF00D, "same reg: port1");
        expect(rdata2, 32'hCAFEF00D, "same reg: port2");

        // 5. combinational read: changing the address updates data with no clock edge
        raddr1 = 5'd1; #1;
        expect(rdata1, 32'hDEADBEEF, "comb read port1 -> x1");
        raddr1 = 5'd2; #1;
        expect(rdata1, 32'hCAFEF00D, "comb read port1 -> x2");
        raddr2 = 5'd1; #1;
        expect(rdata2, 32'hDEADBEEF, "comb read port2 -> x1");

        // 6. write enable = 0 : no write even with a clock edge
        write_reg(5'd3, 32'h11111111);
        @(negedge clk);
        we = 0; waddr = 5'd3; wdata = 32'h22222222;
        @(posedge clk); #1;
        raddr1 = 5'd3; #1;
        expect(rdata1, 32'h11111111, "we=0 keeps x3 unchanged");
        @(posedge clk); #1;
        expect(rdata1, 32'h11111111, "we=0 still unchanged");

        // 7. write only on rising edge
        raddr1 = 5'd4; #1;
        expect(rdata1, 32'd0, "x4 initially zero");
        @(negedge clk);
        we = 1; waddr = 5'd4; wdata = 32'hAAAA5555;
        #2;
        expect(rdata1, 32'd0, "x4 not written while clk low");
        @(posedge clk); #1;
        expect(rdata1, 32'hAAAA5555, "x4 written after rising edge");
        // change data while clk high, then falling edge: must NOT write
        wdata = 32'h12345678;
        #1;
        expect(rdata1, 32'hAAAA5555, "x4 unchanged by wdata change");
        @(negedge clk); #1;
        expect(rdata1, 32'hAAAA5555, "x4 unchanged on falling edge");
        we = 0;

        // 8. read-during-write returns old data until the edge
        raddr1 = 5'd5; #1;
        expect(rdata1, 32'd0, "x5 before write");
        @(negedge clk);
        we = 1; waddr = 5'd5; wdata = 32'hBEEF0005;
        #3;
        expect(rdata1, 32'd0, "x5 old value before edge");
        @(posedge clk); #1;
        expect(rdata1, 32'hBEEF0005, "x5 new value after edge");
        we = 0;

        // 9. write to x0 must be ignored
        write_reg(5'd0, 32'hFFFFFFFF);
        raddr1 = 5'd0; raddr2 = 5'd0; #1;
        expect(rdata1, 32'd0, "x0 stays 0 (port1)");
        expect(rdata2, 32'd0, "x0 stays 0 (port2)");
        write_reg(5'd0, 32'h12345678);
        #1;
        expect(rdata1, 32'd0, "x0 stays 0 after 2nd write");

        // 10. write and read back every register x1..x31
        for (k = 1; k < 32; k = k + 1) write_reg(k[4:0], 32'hA0000000 + k);
        for (k = 1; k < 32; k = k + 1) begin
            raddr1 = k[4:0]; raddr2 = k[4:0]; #1;
            expect(rdata1, 32'hA0000000 + k, "readback x1..x31 port1");
            expect(rdata2, 32'hA0000000 + k, "readback x1..x31 port2");
        end

        $display("----------------------------------------");
        $display("REGFILE TB done: %0d tests, %0d errors", tests, errors);
        if (errors == 0) $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
