`timescale 1ns/1ps
module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    integer errors = 0;
    regfile dut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));
    initial clk = 0;
    always #5 clk = ~clk;
    task expect32(input [31:0] got, input [31:0] exp, input [8*40-1:0] name);
        begin
            if (got !== exp) begin
                errors = errors + 1;
                $display("FAIL %-40s got=%h exp=%h  (t=%0t)", name, got, exp, $time);
            end else
                $display("PASS %-40s val=%h", name, got);
        end
    endtask
    task write_reg(input [4:0] a, input [31:0] d);
        begin
            @(negedge clk);
            waddr = a; wdata = d; we = 1;
            @(posedge clk); #1;
            we = 0;
        end
    endtask
    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        we = 0; raddr1 = 0; raddr2 = 0; waddr = 0; wdata = 0;
        #12;
        write_reg(5'd1,  32'hDEADBEEF);
        write_reg(5'd2,  32'h12345678);
        write_reg(5'd31, 32'hCAFEBABE);
        raddr1 = 5'd1; raddr2 = 5'd2; #2;
        expect32(rdata1, 32'hDEADBEEF, "read x1 on port 1");
        expect32(rdata2, 32'h12345678, "read x2 on port 2");
        raddr1 = 5'd31; raddr2 = 5'd1; #2;
        expect32(rdata1, 32'hCAFEBABE, "read x31 on port 1");
        expect32(rdata2, 32'hDEADBEEF, "read x1 on port 2");
        raddr1 = 5'd2; #1;
        expect32(rdata1, 32'h12345678, "comb read port1 -> x2 (no clk)");
        raddr2 = 5'd31; #1;
        expect32(rdata2, 32'hCAFEBABE, "comb read port2 -> x31 (no clk)");
        raddr1 = 5'd1; raddr2 = 5'd1; #2;
        expect32(rdata1, rdata2, "both ports same reg equal");
        @(negedge clk);
        waddr = 5'd5; wdata = 32'hAAAAAAAA; we = 0;
        @(posedge clk); #1;
        raddr1 = 5'd5; #2;
        expect32(rdata1, 32'h00000000, "we=0 -> x5 unchanged (0)");
        @(posedge clk); #1;
        waddr = 5'd6; wdata = 32'h0BADF00D; we = 1; raddr1 = 5'd6;
        #2;
        expect32(rdata1, 32'h00000000, "no write while clk high (no edge)");
        @(negedge clk); #1;
        expect32(rdata1, 32'h00000000, "no write on falling edge");
        @(posedge clk); #1;
        expect32(rdata1, 32'h0BADF00D, "write occurs on rising edge");
        we = 0;
        @(negedge clk);
        waddr = 5'd7; wdata = 32'h11111111; we = 1;
        #2 wdata = 32'h22222222;
        @(posedge clk); #1; we = 0;
        raddr2 = 5'd7; #2;
        expect32(rdata2, 32'h22222222, "value at clock edge is stored");
        write_reg(5'd0, 32'hFFFFFFFF);
        raddr1 = 5'd0; raddr2 = 5'd0; #2;
        expect32(rdata1, 32'h00000000, "x0 stays 0 after write (port1)");
        expect32(rdata2, 32'h00000000, "x0 stays 0 after write (port2)");
        write_reg(5'd1, 32'h00000001);
        raddr1 = 5'd1; #2;
        expect32(rdata1, 32'h00000001, "overwrite x1");
        raddr2 = 5'd2; #2;
        expect32(rdata2, 32'h12345678, "x2 not disturbed by x1 write");
        if (errors == 0) $display("\nALL REGFILE TESTS PASSED");
        else             $display("\n%0d REGFILE TEST(S) FAILED", errors);
        #10 $finish;
    end
endmodule
