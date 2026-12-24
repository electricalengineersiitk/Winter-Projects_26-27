module testbench;

// Inputs & Outputs:
reg [31:0] a,b;
reg [3:0] alu_ctrl;
wire [31:0] result;
wire zero;

alu uut (a,b,alu_ctrl,result,zero);

initial begin

        $dumpfile("wave.vcd");
        $dumpvars(0,testbench);

        $monitor("a = %0d, B = %0d, result = %0d, alu_ctrl = %0b, zero = %0d", a,b, result, alu_ctrl, zero);
        // TEST CASES: (in the format shown below)
        // ADD
        $display("# ADD");
        alu_ctrl = 4'b0000; a = 32'h00000005; b = 32'h00000003; #10;
        alu_ctrl = 4'b0000; a = 32'hFFFFFFFF; b = 32'h00000001; #10;

        // SUB
        $display("# SUB");
        alu_ctrl = 4'b0001; a = 32'h00000009; b = 32'h00000004; #10;
        alu_ctrl = 4'b0001; a = 32'h12345678; b = 32'h12345678; #10;

        // AND
        $display("# AND");
        alu_ctrl = 4'b0010; a = 32'h0000000F; b = 32'h0000000A; #10;

        // OR
        $display("# OR");
        alu_ctrl = 4'b0011; a = 32'h0000000F; b = 32'h0000000A; #10;

        // XOR
        $display("# XOR");
        alu_ctrl = 4'b0100; a = 32'h0000000F; b = 32'h0000000A; #10;

        // SLL
        $display("# SLL");
        alu_ctrl = 4'b0101; a = 32'h00000003; b = 32'h00000002; #10;

        // SRL
        $display("# SRL");
        alu_ctrl = 4'b0110; a = 32'h0000000C; b = 32'h00000002; #10;

        // SRA (negative number)
        $display("# SRA");
        alu_ctrl = 4'b0111; a = 32'hFFFFFFF4; b = 32'h00000002; #10;

        // SLT (-1 < +1)
        $display("# SRT");
        alu_ctrl = 4'b1000; a = 32'hFFFFFFFF; b = 32'h00000001; #10;

        // SLTU (unsigned: 0xFFFFFFFF > 1)
        $display("# SRTU");
        alu_ctrl = 4'b1001; a = 32'hFFFFFFFF; b = 32'h00000001; #10;

        // Shift amount: lower 5 bits only (35 -> 3)
        $display("# SLL");
        alu_ctrl = 4'b0101; a = 32'h00000001; b = 32'h00000023; #10;

        // Shift amount: lower 5 bits only (33 -> 1)
        $display("# SRL");
        alu_ctrl = 4'b0110; a = 32'h80000000; b = 32'h00000021; #10;

        // Unsupported control code
        $display("# default case");
        alu_ctrl = 4'b1111; a = 32'h00000005; b = 32'h00000003; #10;

        $display("Test Complete");

        $finish;
end

endmodule