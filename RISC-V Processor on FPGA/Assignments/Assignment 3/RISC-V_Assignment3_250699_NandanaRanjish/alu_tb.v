module alu_tb;
  reg [31:0] a, b;
  reg [3:0] alu_ctrl;
  wire [31:0] result;
  wire zero;
  alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

  task test(input [3:0] c, input [31:0] x, y, exp, input expz);
    begin
      alu_ctrl = c; a = x; b = y; #10;
      if (result === exp && zero === expz)
        $display("PASS ctrl=%b a=%h b=%h result=%h zero=%b", c, x, y, result, zero);
      else
        $display("FAIL ctrl=%b a=%h b=%h result=%h (exp %h) zero=%b", c, x, y, result, exp, zero);
    end
  endtask

  initial begin
    $dumpfile("alu.vcd"); $dumpvars(0, alu_tb);
    test(4'b0000, 10, 20, 30, 0);                          // ADD
    test(4'b0001, 20, 5, 15, 0);                           // SUB
    test(4'b0001, 15, 15, 0, 1);                           // SUB equal -> zero=1
    test(4'b0010, 32'hF0F0F0F0, 32'hFF00FF00, 32'hF000F000, 0); // AND
    test(4'b0011, 32'hF0F0F0F0, 32'hFF00FF00, 32'hFFF0FFF0, 0); // OR
    test(4'b0100, 32'hF0F0F0F0, 32'hFF00FF00, 32'h0FF00FF0, 0); // XOR
    test(4'b0101, 1, 4, 16, 0);                            // SLL
    test(4'b0101, 1, 36, 16, 0);                           // SLL uses only b[4:0] (36 -> 4)
    test(4'b0110, 32'h80000000, 4, 32'h08000000, 0);       // SRL
    test(4'b0111, 32'h80000000, 4, 32'hF8000000, 0);       // SRA negative
    test(4'b1000, 32'hFFFFFFFF, 1, 1, 0);                  // SLT: -1 < 1
    test(4'b1001, 32'hFFFFFFFF, 1, 0, 1);                  // SLTU: max < 1 false
    test(4'b1000, 1, 32'hFFFFFFFF, 0, 1);                  // SLT: 1 < -1 false
    test(4'b1001, 1, 32'hFFFFFFFF, 1, 0);                  // SLTU: 1 < max true
    test(4'b1111, 5, 5, 0, 1);                             // unsupported -> 0
    $finish;
  end
endmodule