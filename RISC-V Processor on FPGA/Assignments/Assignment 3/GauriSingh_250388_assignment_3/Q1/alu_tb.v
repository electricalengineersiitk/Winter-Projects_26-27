`timescale 1ns/1ps  // Time unit = 1 ns, precision = 1 ps.

module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;

    // wire signals receive the ALU outputs.
    wire [31:0] result;
    wire zero;

   //Connecting ports by name:
    alu inst (
        .a(a), .b(b), .alu_ctrl(alu_ctrl),
        .res(result), .zero(zero)
    );

    initial begin
        // Create a waveform file for GTKWave and record all signals.
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // Print whenever any displayed signal changes.
        $monitor("t=%0t control=%b a=%h b=%h result=%d (hex: %h) zero=%b",
                  $time, alu_ctrl, a,b,
          result, result, zero);

        // ADD: 12 + 5 = 17.
        a = 32'd12; b = 32'd5; alu_ctrl = 4'b0000; 
        #10;

        // SUB: 12 - 5 = 7.
        alu_ctrl = 4'b0001; 
        #10;

        // Equal operands: 12 - 12 = 0, so zero = 1.
        b = 32'd12; #10;

        // AND: 1100 & 0101 = 0100 = 4.
        b = 32'd5;  //a is 12 in decimal or 1100
        alu_ctrl = 4'b0010; 
        #10;

        // OR: 1100 | 0101 = 1101 = 13, hex is D
        alu_ctrl = 4'b0011; #10;

        // XOR: 1100 ^ 0101 = 1001 = 9.
        alu_ctrl = 4'b0100; #10;

        // SLL: 3 << 2 = 12.
        a = 32'd3; 
        b = 32'd2; 
        alu_ctrl = 4'b0101; 
        #10;

        b = 32'd34; 
        #10;        // b = 34 (binary 100010). Its lower 5 bits are 2.. so shift by 2, giving result 12

        a = -32'sd16;  //-16, signed
        b = 32'd2; 
        alu_ctrl = 4'b0110; 
        #10;

        // SRA: same bits, but the sign is preserved.
        // -16 >>> 2 = -4.
        alu_ctrl = 4'b0111; 
        #10;

        // SLT: Expected: 1.
            a= -32'sd8; //-8 as signed, 4294967288 as unsigned
            b = 32'd6;        
        alu_ctrl = 4'b1000; 
        #10;

        // set less than unsigned: expected 0
        alu_ctrl = 4'b1001; #10;

        // Unsupported selector: result = 0, zero = 1.
        alu_ctrl = 4'b1111; #10;

        $finish; // Stop simulation.
    end
endmodule
