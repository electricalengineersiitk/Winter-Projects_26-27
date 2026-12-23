module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        $monitor("t=%0t | ctrl=%b | a=%h | b=%h | result=%h | zero=%b", $time, alu_ctrl, a, b, result, zero);

        alu_ctrl = 4'b0000; a = 32'd10;        b = 32'd5;         #10; // result = 15, zero = 0
        alu_ctrl = 4'b0001; a = 32'd10;        b = 32'd4;         #10; // result = 6, zero = 0
        alu_ctrl = 4'b0001; a = 32'd25;        b = 32'd25;        #10; // result = 0, zero = 1
        alu_ctrl = 4'b0010; a = 32'hf0f0_0f0f; b = 32'h0ff0_0ff0; #10; // result = 32'h00f0_0f00, zero = 0
        alu_ctrl = 4'b0011; a = 32'hF0F0_0000; b = 32'h0000_0F0F; #10; // result = 32'hF0F0_0F0F, zero = 0
        alu_ctrl = 4'b0100; a = 32'hAAAA_5555; b = 32'hFFFF_0000; #10; // result = 32'h5555_5555, zero = 0
        alu_ctrl = 4'b0101; a = 32'd5;         b = 32'd2;         #10; // result = 32'd20, zero = 0
        alu_ctrl = 4'b0101; a = 32'd5;         b = 32'd34;        #10; // result = 32'd20, zero = 0
        alu_ctrl = 4'b0110; a = 32'h8000_0000; b = 32'd4;         #10; // result = 32'h0800_0000, zero = 0
        alu_ctrl = 4'b0111; a = 32'hFFFF_FFF0; b = 32'd2;         #10; // result = 32'hFFFF_FFFC, zero = 0
        alu_ctrl = 4'b1000; a = 32'hFFFF_FFFF; b = 32'd1;         #10; // result = 32'd1, zero = 0
        alu_ctrl = 4'b1001; a = 32'hFFFF_FFFF; b = 32'd1;         #10; // result = 32'd0, zero = 1
        alu_ctrl = 4'b1111; a = 32'd10;        b = 32'd5;         #10; // result = 32'd0, zero = 1
        $finish;
    end
endmodule