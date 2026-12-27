module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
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

    // Clock: flips every 5ns
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        // Reset inputs
        we = 0;
        raddr1 = 5'b00000; raddr2 = 5'b00000;
        waddr  = 5'b00000; wdata  = 32'b0;

        // 1. Write 10 to x1 (check before and after posedge)
        #2;
        we = 1; waddr = 5'b00001; wdata = 32'b1010;
        raddr1 = 5'b00001;
        #8;

        // 2. Write 5 to x2
        we = 1; waddr = 5'b00010; wdata = 32'b0101;
        raddr2 = 5'b00010;
        #10;

        // 3. Read both ports, then swap
        we = 0;
        raddr1 = 5'b00001; raddr2 = 5'b00010; #5;
        raddr1 = 5'b00010; raddr2 = 5'b00001; #5;

        // 4. Write disabled (x1 stays 10)
        we = 0; waddr = 5'b00001; wdata = 32'b1111;
        raddr1 = 5'b00001; #10;

        // 5. Try writing to x0 (must stay 0)
        we = 1; waddr = 5'b00000; wdata = 32'b1100;
        raddr1 = 5'b00000; #10;

        $finish;
    end
endmodule