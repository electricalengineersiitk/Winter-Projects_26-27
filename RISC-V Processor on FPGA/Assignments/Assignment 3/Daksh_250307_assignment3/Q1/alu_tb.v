module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        alu_ctrl = 4'b0000; a = 32'd25;         b = 32'd17;         #10;
        alu_ctrl = 4'b0001; a = 32'd25;         b = 32'd17;         #10;
        alu_ctrl = 4'b0001; a = 32'd99;         b = 32'd99;         #10;
        alu_ctrl = 4'b0010; a = 32'hF0F000FF;   b = 32'h0FF00F0F;   #10;
        alu_ctrl = 4'b0011; a = 32'hF0F000FF;   b = 32'h0FF00F0F;   #10;
        alu_ctrl = 4'b0100; a = 32'hF0F000FF;   b = 32'h0FF00F0F;   #10;
        alu_ctrl = 4'b0101; a = 32'h00000003;   b = 32'd4;          #10;
        alu_ctrl = 4'b0110; a = 32'h80000000;   b = 32'd4;          #10;
        alu_ctrl = 4'b0111; a = 32'h80000000;   b = 32'd4;          #10;
        alu_ctrl = 4'b1000; a = 32'hFFFFFFFF;   b = 32'd1;          #10;
        alu_ctrl = 4'b1001; a = 32'hFFFFFFFF;   b = 32'd1;          #10;
        $finish;
    end
endmodule
