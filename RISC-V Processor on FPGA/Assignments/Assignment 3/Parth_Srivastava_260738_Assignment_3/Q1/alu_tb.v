module alu_tb;
    reg  [31:0] a;
    reg [31:0] b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;
                                // inputs are reg
                                // outputs are wire

    alu uut (a, b, alu_ctrl, result, zero);   // unit under test

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, alu_tb);
        $monitor("%0t: ctrl =%b | a=%h (%0d) , b=%h (%0d) | res=%h (%0d) | zero=%b", $time, alu_ctrl, a, a, b, b, result, result, zero);
        // ADD (0000): a > b, a < b, a == b
        a = 32'd20; b = 32'd5;  alu_ctrl = 4'b0000; #10;
        a = 32'd5;  b = 32'd20; alu_ctrl = 4'b0000; #10;
        a = 32'd10; b = 32'd10; alu_ctrl = 4'b0000; #10;
        a = -32'sd6; b = 32'sd2; alu_ctrl = 4'b0000; #10;

        // SUB (0001): a > b, a < b, equal operands -> zero=1
        a = 32'd20; b = 32'd5;  alu_ctrl = 4'b0001; #10;
        a = 32'd5;  b = 32'd20; alu_ctrl = 4'b0001; #10;
        a = 32'd15; b = 32'd15; alu_ctrl = 4'b0001; #10;

        // AND (0010), OR (0011), XOR (0100) with a > b, a < b, a == b
        a = 32'hF000_0000; b = 32'h0F00_0000; alu_ctrl = 4'b0010; #10;
        a = 32'h0F00_0000; b = 32'hF000_0000; alu_ctrl = 4'b0010; #10;
        a = 32'hAAAA_5555; b = 32'hAAAA_5555; alu_ctrl = 4'b0010; #10;

        a = 32'hF000_0000; b = 32'h0000_000F; alu_ctrl = 4'b0011; #10;
        a = 32'h0000_000F; b = 32'hF000_0000; alu_ctrl = 4'b0011; #10;
        a = 32'h1234_0000; b = 32'h1234_0000; alu_ctrl = 4'b0011; #10;

        a = 32'hFF00_0000; b = 32'h0FF0_0000; alu_ctrl = 4'b0100; #10;
        a = 32'h0FF0_0000; b = 32'hFF00_0000; alu_ctrl = 4'b0100; #10;
        a = 32'h55AA_55AA; b = 32'h55AA_55AA; alu_ctrl = 4'b0100; #10;

        // SLL (0101), SRL (0110), SRA (0111) with 5-bit shift amount & negative a
        a = 32'd20;    b = 32'd2;     alu_ctrl = 4'b0101; #10; // a > b (pos): 20 << 2 = 80
        a = 32'd3;     b = 32'd5;     alu_ctrl = 4'b0101; #10; // a < b (pos): 3 << 5 = 96
        a = 32'd4;     b = 32'd4;     alu_ctrl = 4'b0101; #10; // a == b (pos): 4 << 4 = 64
        a = -32'sd5;   b = 32'd2;     alu_ctrl = 4'b0101; #10; // neg a, pos b: -5 << 2 = -20
        a = -32'sd4;   b = -32'sd2;   alu_ctrl = 4'b0101; #10; // both neg: (-2)[4:0]=30 -> -4 << 30 = 0 (zero=1)
        a = 32'd6;     b = 32'd33;    alu_ctrl = 4'b0101; #10; // shamt wrap: 33[4:0]=1 -> 6 << 1 = 12

        a = 32'd32;    b = 32'd2;     alu_ctrl = 4'b0110; #10; // a > b (pos): 32 >> 2 = 8
        a = 32'd2;     b = 32'd5;     alu_ctrl = 4'b0110; #10; // a < b (pos): 2 >> 5 = 0 (zero=1)
        a = 32'd3;     b = 32'd3;     alu_ctrl = 4'b0110; #10; // a == b (pos): 3 >> 3 = 0 (zero=1)
        a = -32'sd8;   b = 32'd2;     alu_ctrl = 4'b0110; #10; // neg a (0xFFFFFFF8) >> 2 = 0x3FFFFFFE (0 fill)
        a = -32'sd16;  b = -32'sd1;   alu_ctrl = 4'b0110; #10; // both neg: (-1)[4:0]=31 -> 0xFFFFFFF0 >> 31 = 1
        a = 32'h8000_0000; b = 32'd32; alu_ctrl = 4'b0110; #10; // shamt wrap: 32[4:0]=0 -> 0x8000_0000

        a = 32'd32;    b = 32'd2;     alu_ctrl = 4'b0111; #10; // a > b (pos): 32 >>> 2 = 8
        a = 32'd2;     b = 32'd5;     alu_ctrl = 4'b0111; #10; // a < b (pos): 2 >>> 5 = 0 (zero=1)
        a = 32'd4;     b = 32'd4;     alu_ctrl = 4'b0111; #10; // a == b (pos): 4 >>> 4 = 0 (zero=1)
        a = -32'sd5;   b = 32'd2;     alu_ctrl = 4'b0111; #10; // neg a, pos b: -5 >>> 2 = -2 (0xFFFFFFFE)
        a = -32'sd5;   b = 32'd1;     alu_ctrl = 4'b0111; #10; // neg a, pos b: -5 >>> 1 = -3 (0xFFFFFFFD)
        a = -32'sd16;  b = 32'd2;     alu_ctrl = 4'b0111; #10; // neg a: -16 >>> 2 = -4
        a = -32'sd2;   b = 32'd5;     alu_ctrl = 4'b0111; #10; // neg a: -2 >>> 5 = -1 (0xFFFFFFFF)
        a = -32'sd8;   b = -32'sd8;   alu_ctrl = 4'b0111; #10; // both neg, a == b: (-8)[4:0]=24 -> -8 >>> 24 = -1
        a = -32'sd32;  b = 32'd34;    alu_ctrl = 4'b0111; #10; // shamt wrap: 34[4:0]=2 -> -32 >>> 2 = -8

        // SLT (1000) and SLTU (1001): -1 vs +1, plus a > b, a < b, a == b
        a = -32'sd1; b = 32'sd1;  alu_ctrl = 4'b1000; #10; // SLT: -1 < +1 -> 1
        a =  32'sd1; b = -32'sd1; alu_ctrl = 4'b1000; #10; // SLT: +1 < -1 -> 0
        a =  32'sd5; b = 32'sd5;  alu_ctrl = 4'b1000; #10; // SLT: equal -> 0

        a = -32'sd1; b = 32'sd1;  alu_ctrl = 4'b1001; #10; // SLTU: 0xFFFFFFFF < 1 -> 0
        a =  32'sd1; b = -32'sd1; alu_ctrl = 4'b1001; #10; // SLTU: 1 < 0xFFFFFFFF -> 1
        a =  32'sd5; b = 32'sd5;  alu_ctrl = 4'b1001; #10; // SLTU: equal -> 0

        // Unsupported control codes -> result = 0, zero = 1
        a = 32'hDEAD_BEEF; b = 32'h1234_5678; alu_ctrl = 4'b1010; #10;
        a = -32'sd10;       b = 32'sd20;        alu_ctrl = 4'b1111; #10;

        $finish;
    end
endmodule