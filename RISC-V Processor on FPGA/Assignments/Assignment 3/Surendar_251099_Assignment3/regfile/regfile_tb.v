module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer errors = 0;

    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));

    // Clock: period 10
    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [31:0] got, input [31:0] exp, input [8*26-1:0] name);
        begin
            if (got !== exp) begin
                $display("FAIL %0s: got %h, expected %h", name, got, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: %h", name, got);
        end
    endtask

    // Drive a write on the falling edge, let the rising edge capture it, then disable
    task write_reg(input [4:0] a, input [31:0] d);
        begin
            @(negedge clk);
            we = 1; waddr = a; wdata = d;
            @(posedge clk);
            #1 we = 0;
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        #12;

        // 1. Initial values are 0
        raddr1 = 5'd1; raddr2 = 5'd2; #1;
        check(rdata1, 32'd0, "initial x1");
        check(rdata2, 32'd0, "initial x2");

        // 2. Write and read back
        write_reg(5'd1, 32'hDEADBEEF);
        raddr1 = 5'd1; #1;
        check(rdata1, 32'hDEADBEEF, "write/read x1");

        write_reg(5'd2, 32'h12345678);
        // 3. Both read ports at once
        raddr1 = 5'd1; raddr2 = 5'd2; #1;
        check(rdata1, 32'hDEADBEEF, "dual read port1 (x1)");
        check(rdata2, 32'h12345678, "dual read port2 (x2)");

        // 4. Combinational read: swap addresses, no clock edge needed
        raddr1 = 5'd2; raddr2 = 5'd1; #1;
        check(rdata1, 32'h12345678, "comb read port1 (x2)");
        check(rdata2, 32'hDEADBEEF, "comb read port2 (x1)");

        // 5. Write enable = 0 blocks the write
        @(negedge clk);
        we = 0; waddr = 5'd3; wdata = 32'hAAAAAAAA;
        @(posedge clk); #1;
        raddr1 = 5'd3; #1;
        check(rdata1, 32'd0, "we=0 no write (x3)");

        // 6. Write only on the rising edge
        @(negedge clk);
        we = 1; waddr = 5'd4; wdata = 32'h11111111; raddr1 = 5'd4;
        #2;
        check(rdata1, 32'd0, "before edge x4 still 0");
        @(posedge clk); #1;
        check(rdata1, 32'h11111111, "after edge x4 written");
        wdata = 32'h22222222; #2;   // change data while clock is high
        check(rdata1, 32'h11111111, "wdata change no effect");
        we = 0;

        // 7. Write to x0 is ignored
        write_reg(5'd0, 32'hFFFFFFFF);
        raddr1 = 5'd0; raddr2 = 5'd0; #1;
        check(rdata1, 32'd0, "x0 stays 0 (port1)");
        check(rdata2, 32'd0, "x0 stays 0 (port2)");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        #10 $finish;
    end
endmodule