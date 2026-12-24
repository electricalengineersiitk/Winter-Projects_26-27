module alu_tb;
  reg  [31:0] a, b;
  reg  [3:0]  alu_ctrl;
  wire [31:0] result;
  wire        zero;

  alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

  task check(input [3:0] c, input [31:0] x, y, input [31:0] exp_r, input exp_z);
    begin
      alu_ctrl = c; a = x; b = y;
      #10;
      if (result !== exp_r || zero !== exp_z)
        $display("FAIL ctrl=%b a=%h b=%h got=%h zero=%b exp=%h zero=%b",
                 c, x, y, result, zero, exp_r, exp_z);
      else
        $display("PASS ctrl=%b a=%h b=%h result=%h zero=%b", c, x, y, result, zero);
    end
  endtask

  initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, alu_tb);

    check(4'b0000, 32'd5,        32'd3,        32'd8,        1'b0); // ADD
    check(4'b0001, 32'd5,        32'd3,        32'd2,        1'b0); // SUB
    check(4'b0001, 32'd7,        32'd7,        32'd0,        1'b1); // SUB equal -> zero=1
    check(4'b0010, 32'hF0F0F0F0, 32'hFF00FF00, 32'hF000F000, 1'b0); // AND
    check(4'b0011, 32'hF0F0F0F0, 32'hFF00FF00, 32'hFFF0FFF0, 1'b0); // OR
    check(4'b0100, 32'hF0F0F0F0, 32'hFF00FF00, 32'h0FF00FF0, 1'b0); // XOR
    check(4'b0101, 32'd1,        32'd4,        32'h00000010, 1'b0); // SLL
    check(4'b0101, 32'd1,        32'h00000024, 32'h00000010, 1'b0); // SLL, only low 5 bits used
    check(4'b0110, 32'h80000000, 32'd4,        32'h08000000, 1'b0); // SRL
    check(4'b0111, 32'h80000000, 32'd4,        32'hF8000000, 1'b0); // SRA negative
    check(4'b1000, 32'hFFFFFFFF, 32'd1,        32'd1,        1'b0); // SLT  (-1 < 1)
    check(4'b1001, 32'hFFFFFFFF, 32'd1,        32'd0,        1'b1); // SLTU (big > 1)
    check(4'b1111, 32'd123,      32'd456,      32'd0,        1'b1); // unsupported code

    $finish;
  end
endmodule