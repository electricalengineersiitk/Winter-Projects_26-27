module regfile_tb;
    reg clk, we;
    reg [4:0] raddr1, raddr2, waddr;
    reg [31:0] wdata;
    wire [31:0] rdata1, rdata2;
    regfile uut (.clk(clk), .we(we),
                 .raddr1(raddr1), .raddr2(raddr2), .waddr(waddr),
                 .wdata(wdata), .rdata1(rdata1), .rdata2(rdata2));
                 initial clk=0;
                 always #5 clk=~clk;
                 initial begin
                    $dumpfile("regfile.vcd");
                    $dumpvars(0,regfile_tb);
                    we=1'b0; raddr1=5'b00001; raddr2=5'b00010; waddr=5'b00011;
                    wdata=32'b1;#5;
                    we=1'b1; raddr1=5'b00001; raddr2=5'b00010; waddr=5'b00010;
                    wdata=32'b1;#5;
                    we=1'b0; raddr1=5'b00001; raddr2=5'b00010; waddr=5'b00010;
                    wdata=32'b1;#5;
                    we=1'b1; raddr1=5'b00000; raddr2=5'b00010; waddr=5'b00000;
                    wdata=32'b1;#5;
                $finish;
                end
    
endmodule