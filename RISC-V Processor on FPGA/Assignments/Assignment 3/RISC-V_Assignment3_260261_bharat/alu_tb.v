`timescale 1ns/1ns

module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;

    alu dut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        $monitor("t=%0t | ctrl=%b | a=%h b=%h | result=%h zero=%b",
                 $time, alu_ctrl, a, b, result, zero);

        
        a = 32'd15; b = 32'd10; alu_ctrl = 4'b0000;
        #10;

       
        a = 32'd15; b = 32'd10; alu_ctrl = 4'b0001;
        #10;

        
        a = 32'd25; b = 32'd25; alu_ctrl = 4'b0001;
        #10;

       
        a = 32'hF0F000FF; b = 32'h0FF00F0F; alu_ctrl = 4'b0010;
        #10;

        
        a = 32'hF0F000FF; b = 32'h0FF00F0F; alu_ctrl = 4'b0011;
        #10;

        
        a = 32'hF0F000FF; b = 32'h0FF00F0F; alu_ctrl = 4'b0100;
        #10;

        
        a = 32'h00000001; b = 32'd33; alu_ctrl = 4'b0101;
        #10;

        
        a = 32'h80000000; b = 32'd33; alu_ctrl = 4'b0110;
        #10;

       
        a = 32'h80000000; b = 32'd36; alu_ctrl = 4'b0111;
        #10;

       
        a = 32'hFFFFFFFF; b = 32'h00000001; alu_ctrl = 4'b1000;
        #10;

        
        a = 32'hFFFFFFFF; b = 32'h00000001; alu_ctrl = 4'b1001;
        #10;

        
        a = 32'h12345678; b = 32'h87654321; alu_ctrl = 4'b1111;
        #10;

        $finish;
    end
endmodule
