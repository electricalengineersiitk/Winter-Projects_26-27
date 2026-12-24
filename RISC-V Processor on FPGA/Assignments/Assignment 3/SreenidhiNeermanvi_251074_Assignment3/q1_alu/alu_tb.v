
module alu_tb;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;

    wire [31:0] result;
    wire zero;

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

        
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0000;
        #10;

      
        a = 32'd10; b = 32'd5; alu_ctrl = 4'b0001;
        #10;

        
        a = 32'hF0F0F0F0; b = 32'h0FF00FF0;
        alu_ctrl = 4'b0010;
        #10;

        
        a = 32'hF0F0F0F0; b = 32'h0FF00FF0;
        alu_ctrl = 4'b0011;
        #10;

        
        a = 32'hAAAAAAAA; b = 32'h55555555;
        alu_ctrl = 4'b0100;
        #10;

        
        a = 32'd5; b = 32'd2; alu_ctrl = 4'b0101;
        #10;

        
        a = 32'h80000000; b = 32'd2;
        alu_ctrl = 4'b0110;
        #10;

        
        a = 32'h80000000; b = 32'd2;
        alu_ctrl = 4'b0111;
        #10;

        
        a = 32'hFFFFFFFF; b = 32'd1;
        alu_ctrl = 4'b1000;
        #10;

        
        a = 32'hFFFFFFFF; b = 32'd1;
        alu_ctrl = 4'b1001;
        #10;

        
        a = 32'd25; b = 32'd25;
        alu_ctrl = 4'b0001;
        #10;

        
        a = 32'd10; b = 32'd5;
        alu_ctrl = 4'b1010;
        #10;

        $finish;

    end

endmodule
