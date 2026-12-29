module alu_tb;
    reg  [31:0] a, b;
    reg  [3:0]  alu_ctrl;
    wire [31:0] result;
    wire        zero;
    integer errors = 0;

    alu dut (.a(a), .b(b), .alu_ctrl(alu_ctrl), .result(result), .zero(zero));

    task run(input [3:0] ctrl, input [31:0] x, y,
             input [31:0] exp_r, input exp_z,
             input [8*12-1:0] name);
        begin
            alu_ctrl = ctrl; a = x; b = y;
            #10;
            if (result !== exp_r || zero !== exp_z) begin
                $display("FAIL %0s: got %h (zero=%b), expected %h (zero=%b)",
                         name, result, zero, exp_r, exp_z);
                errors = errors + 1;
            end else
                $display("PASS %0s: result=%h zero=%b", name, result, zero);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        // ADD
        run(4'b0000, 32'd5,         32'd7,        32'd12,       0, "ADD");
        run(4'b0000, 32'hFFFFFFFF,  32'd1,        32'd0,        1, "ADD wrap");
        // SUB
        run(4'b0001, 32'd10,        32'd3,        32'd7,        0, "SUB");
        run(4'b0001, 32'd25,        32'd25,       32'd0,        1, "SUB equal");
        // Logic
        run(4'b0010, 32'hF0F0F0F0,  32'h0FF00FF0, 32'h00F000F0, 0, "AND");
        run(4'b0011, 32'hF0F0F0F0,  32'h0FF00FF0, 32'hFFF0FFF0, 0, "OR");
        run(4'b0100, 32'hF0F0F0F0,  32'h0FF00FF0, 32'hFF00FF00, 0, "XOR");
        // Shifts
        run(4'b0101, 32'd1,         32'd4,        32'h00000010, 0, "SLL");
        run(4'b0101, 32'd1,         32'h00000025, 32'h00000020, 0, "SLL b[4:0]"); // 0x25 -> shift by 5
        run(4'b0110, 32'h80000000,  32'd4,        32'h08000000, 0, "SRL");
        run(4'b0111, 32'h80000000,  32'd4,        32'hF8000000, 0, "SRA neg");
        run(4'b0111, 32'hFFFFFFF0,  32'd2,        32'hFFFFFFFC, 0, "SRA -16");
        run(4'b0111, 32'h40000000,  32'd4,        32'h04000000, 0, "SRA pos");
        // SLT / SLTU : -1 vs +1
        run(4'b1000, 32'hFFFFFFFF,  32'd1,        32'd1,        0, "SLT -1<1");
        run(4'b1001, 32'hFFFFFFFF,  32'd1,        32'd0,        1, "SLTU max<1");
        run(4'b1000, 32'd1,         32'hFFFFFFFF, 32'd0,        1, "SLT 1<-1");
        run(4'b1001, 32'd1,         32'hFFFFFFFF, 32'd1,        0, "SLTU 1<max");
        // Unsupported code
        run(4'b1111, 32'h12345678,  32'h9ABCDEF0, 32'd0,        1, "default");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        #10 $finish;
    end
endmodule