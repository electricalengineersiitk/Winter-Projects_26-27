// Code your design here

module regfile_tb;

    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;

    regfile dut (
        .clk(clk), .we(we),
        .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
        .wdata(wdata),
        .rdata1(rdata1), .rdata2(rdata2)
    );


    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        we = 0;
        raddr1 = 0;
        raddr2 = 0;
        waddr = 0;
        wdata = 0;

        // Test 1: Write data into register x5
        @(negedge clk);
        we = 1;
        waddr = 5;
        wdata = 32'h12345678;

        @(posedge clk);
        #1;

       
        @(negedge clk);
        waddr = 10;
        wdata = 32'hABCDEF12;

        @(posedge clk);
        #1;

        
        we = 0;
        raddr1 = 5;
        raddr2 = 10;
        #1;
        $display("Test 3: Read Port 1 = %h, Read Port 2 = %h",
                 rdata1, rdata2);

        
        @(negedge clk);
        we = 0;
        waddr = 5;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;
        $display("Test 4: Write disabled, x5 = %h", rdata1);

        @(negedge clk);
        we = 1;
        waddr = 5;
        wdata = 32'hCAFEBABE;
        #1;
        $display("Test 5: Before rising edge, x5 = %h", rdata1);

        @(posedge clk);
        #1;
        $display("Test 5: After rising edge, x5 = %h", rdata1);

        
        @(negedge clk);
        waddr = 0;
        wdata = 32'hFFFFFFFF;

        @(posedge clk);
        #1;
        raddr1 = 0;
        raddr2 = 0;
        #1;
        $display("Test 6: x0 Read Port 1 = %h, Read Port 2 = %h",
                 rdata1, rdata2);

        $display("All register file tests completed.");

        $finish;
    end

endmodule
