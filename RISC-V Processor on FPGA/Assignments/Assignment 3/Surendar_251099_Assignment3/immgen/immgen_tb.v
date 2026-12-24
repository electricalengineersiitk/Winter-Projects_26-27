module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    wire imm_bit0 = imm[0];
    integer errors = 0;

    immgen dut (.instr(instr), .imm(imm));

    // Build instructions from fields (layouts from the class slides)
    function [31:0] mk_i(input [11:0] im, input [6:0] opc);
        mk_i = {im, 5'd1, 3'b010, 5'd5, opc};
    endfunction

    function [31:0] mk_s(input [11:0] im);
        mk_s = {im[11:5], 5'd2, 5'd1, 3'b010, im[4:0], 7'b0100011};
    endfunction

    function [31:0] mk_b(input [12:0] off);
        mk_b = {off[12], off[10:5], 5'd2, 5'd1, 3'b000, off[4:1], off[11], 7'b1100011};
    endfunction

    task check(input [31:0] ins, input [31:0] exp, input [8*14-1:0] name);
        begin
            instr = ins;
            #10;
            if (imm !== exp) begin
                $display("FAIL %0s: got %h, expected %h", name, imm, exp);
                errors = errors + 1;
            end else
                $display("PASS %0s: imm=%h", name, imm);
        end
    endtask

    task check_b_bit0(input [8*14-1:0] name);
        begin
            if (imm[0] !== 1'b0) begin
                $display("FAIL %0s: B-type imm[0] is not 0", name);
                errors = errors + 1;
            end else
                $display("PASS %0s: imm[0]=0", name);
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type: ADDI
        check(mk_i(12'd10,   7'b0010011), 32'd10,       "ADDI +10");
        check(mk_i(12'hFFB,  7'b0010011), 32'hFFFFFFFB, "ADDI -5");
        check(mk_i(12'h7FF,  7'b0010011), 32'h000007FF, "ADDI max");
        check(mk_i(12'h800,  7'b0010011), 32'hFFFFF800, "ADDI min");
        // I-type: LW
        check(mk_i(12'd8,    7'b0000011), 32'd8,        "LW +8");
        check(mk_i(12'hFFC,  7'b0000011), 32'hFFFFFFFC, "LW -4");

        // S-type: SW
        check(mk_s(12'd8),   32'd8,        "SW +8");
        check(mk_s(12'hFF8), 32'hFFFFFFF8, "SW -8");
        check(mk_s(12'h7FF), 32'h000007FF, "SW max");

        // B-type: BEQ
        check(mk_b(13'd16),     32'd16,       "BEQ +16");       check_b_bit0("BEQ +16");
        check(mk_b(13'h1FF0),   32'hFFFFFFF0, "BEQ -16");       check_b_bit0("BEQ -16");
        check(mk_b(13'd4094),   32'd4094,     "BEQ +4094");     check_b_bit0("BEQ +4094");
        check(mk_b(13'h1000),   32'hFFFFF000, "BEQ -4096");     check_b_bit0("BEQ -4096");

        // Other opcodes -> 0
        check({7'b0, 5'd2, 5'd1, 3'b000, 5'd3, 7'b0110011}, 32'd0, "R-type ADD");
        check({20'h12345, 5'd5, 7'b0110111},               32'd0, "LUI");

        if (errors == 0) $display("ALL TESTS PASSED");
        else             $display("%0d TEST(S) FAILED", errors);
        #10 $finish;
    end
endmodule