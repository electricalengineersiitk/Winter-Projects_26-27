
module alu_tb;

    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero;

    alu uut (
        .a(a),
        .b(b),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero)
    );

    initial begin
         $dumpfile("alu.vcd");
         $dumpvars(0, alu_tb);
        a = 5; b = 3; alu_ctrl = 4'b0000; #10;
        $display("ADD: %0d", result);

        a = 5; b = 5; alu_ctrl = 4'b0001; #10;
        $display("SUB: %0d, zero = %b", result, zero);

        a = 5; b = 3; alu_ctrl = 4'b0010; #10;
        $display("AND: %0d", result);

        a = 5; b = 3; alu_ctrl = 4'b0011; #10;
        $display("OR: %0d", result);

        a = 5; b = 3; alu_ctrl = 4'b0100; #10;
        $display("XOR: %0d", result);

        a = 5; b = 2; alu_ctrl = 4'b0101; #10;
        $display("SLL: %0d", result);

        a = 20; b = 2; alu_ctrl = 4'b0110; #10;
        $display("SRL: %0d", result);

        a = -8; b = 1; alu_ctrl = 4'b0111; #10;
        $display("SRA: %0d", $signed(result));

        a = -1; b = 1; alu_ctrl = 4'b1000; #10;
        $display("SLT: %0d", result);

        a = -1; b = 1; alu_ctrl = 4'b1001; #10;
        $display("SLTU: %0d", result);

        a = 10; b = 5; alu_ctrl = 4'b1010; #10;
        $display("Unsupported control code: %0d", result);

        $finish;
    end

endmodule
