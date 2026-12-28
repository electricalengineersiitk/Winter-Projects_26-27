`timescale 1ns/1ps

module regfile_tb;
    reg         clk;
    reg         we;
    reg  [4:0]  rs1;
    reg  [4:0]  rs2;
    reg  [4:0]  rd;
    reg  [31:0] wd;
    wire [31:0] rd1;
    wire [31:0] rd2;

    regfile dut (
        .clk(clk),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);
        $monitor("t=%0t we=%b rd=%0d wd=%h rs1=%0d rs2=%0d -> rd1=%h rd2=%h",
                 $time, we, rd, wd, rs1, rs2, rd1, rd2);

        // Attempt to write to x0 (must stay 0)
        we = 1'b1; rd = 5'd0;  wd = 32'hDEADBEEF; rs1 = 5'd0; rs2 = 5'd0; #10;
        // Write to x5
        we = 1'b1; rd = 5'd5;  wd = 32'h12345678; rs1 = 5'd5; rs2 = 5'd0; #10;
        // Write to x10
        we = 1'b1; rd = 5'd10; wd = 32'hCAFEBABE; rs1 = 5'd5; rs2 = 5'd10; #10;
        // Disabled write (we=0) must not overwrite x5
        we = 1'b0; rd = 5'd5;  wd = 32'hFFFFFFFF; rs1 = 5'd5; rs2 = 5'd10; #10;
        // Read x0 and x10
        we = 1'b0; rd = 5'd0;  wd = 32'd0;         rs1 = 5'd0; rs2 = 5'd10; #10;

        $finish;
    end
endmodule
