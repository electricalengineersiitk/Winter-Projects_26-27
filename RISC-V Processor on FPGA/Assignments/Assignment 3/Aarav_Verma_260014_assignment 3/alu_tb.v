module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_ctrl;
    wire [31:0] res;
    wire zero;
    integer errors;

    alu dut (a, b, alu_ctrl, res, zero);

    task check;
        input [3:0]  op;
        input [31:0] in_a, in_b, exp_res;
        begin
            alu_ctrl = op;
            a        = in_a;
            b        = in_b;
            #1;
            if (res !== exp_res || zero !== (exp_res == 32'b0)) begin
                $display("FAIL: op=0x%h a=0x%08h b=0x%08h | got res=0x%08h zero=%b | exp res=0x%08h zero=%b",
                         op, in_a, in_b, res, zero, exp_res, (exp_res == 32'b0));
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        errors = 0;

        // ADD (4'b0000)
        check(4'b0000, 32'd10,        32'd25,        32'd35);
        check(4'b0000, 32'hffff_ffff, 32'd1,         32'h0000_0000); // wrap to 0 (zero=1)
        check(4'b0000, 32'h7fff_ffff, 32'd1,         32'h8000_0000); // signed overflow wrap

        // SUB (4'b0001)
        check(4'b0001, 32'd25,        32'd10,        32'd15);
        check(4'b0001, 32'h1234_5678, 32'h1234_5678, 32'h0000_0000); // equal (zero=1)
        check(4'b0001, 32'd0,         32'd1,         32'hffff_ffff); // underflow to -1

        // AND (4'b0010)
        check(4'b0010, 32'hf0f0_0f0f, 32'h0f0f_f0f0, 32'h0000_0000);

        // OR (4'b0011)
        check(4'b0011, 32'hf0f0_0f0f, 32'h0f0f_f0f0, 32'hffff_ffff);

        // XOR (4'b0100)
        check(4'b0100, 32'haaaa_5555, 32'hffff_0000, 32'h5555_5555);
        check(4'b0100, 32'hdead_beef, 32'hdead_beef, 32'h0000_0000); // self-xor (zero=1)

        // SLL (4'b0101)
        check(4'b0101, 32'h0000_0001, 32'd4,  32'h0000_0010);
        check(4'b0101, 32'h0000_0001, 32'd33, 32'h0000_0002); // a shifts by 1

        // SRL (4'b0110) - logical right shift (zero-fill)
        check(4'b0110, 32'h8000_0000, 32'd4,         32'h0800_0000);
        check(4'b0110, 32'h8000_0000, 32'd33,        32'h4000_0000); // a shifts by 1

        // SRA (4'b0111) - arithmetic right shift (sign-extend)
        check(4'b0111, 32'h8000_0000, 32'd4,         32'hf800_0000); // negative sign-extends
        check(4'b0111, 32'h4000_0000, 32'd4,         32'h0400_0000); // positive zero-extends
        check(4'b0111, 32'h8000_0000, 32'h0000_0404, 32'hf800_0000); // SRAI imm[10]=1 ignored
        check(4'b0111, 32'h0000_1000, 32'h0000_0020, 32'h0000_1000); // b[5] = 1 ignored

        // SLT (4'b1000) - signed
        check(4'b1000, 32'hffff_ffff, 32'd1,         32'd1);         // -1 < 1
        check(4'b1000, 32'd1,         32'hffff_ffff, 32'd0);         // 1 < -1 (false)
        check(4'b1000, 32'h8000_0000, 32'h7fff_ffff, 32'd1);         // min_int < max_int
        check(4'b1000, 32'd5,         32'd5,         32'd0);         // equal

        // SLTU (4'b1001) - unsigned
        check(4'b1001, 32'hffff_ffff, 32'd1,         32'd0);         // 4294967295 < 1 (false)
        check(4'b1001, 32'd1,         32'hffff_ffff, 32'd1);         // 1 < 4294967295
        check(4'b1001, 32'h8000_0000, 32'h7fff_ffff, 32'd0);         // unsigned MSB > 0x7fffffff

        // Default (unused alu_ctrl)
        check(4'hF, 32'hdead_beef, 32'hcafe_babe, 32'h0000_0000);

        if (errors == 0)
            $display("PASS: alu_tb passed all tests.");
        else
            $display("FAIL: alu_tb had %0d error(s).", errors);

        $finish;
    end
endmodule