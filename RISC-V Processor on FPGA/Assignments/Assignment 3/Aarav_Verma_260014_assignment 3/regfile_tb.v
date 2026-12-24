module regfile_tb;
    reg clk;
    reg we;
    reg [4:0] ra1, ra2, wa;
    reg [31:0] wd;
    wire [31:0] rd1, rd2;
    integer errors;

    regfile dut (
        .clk(clk),
        .we(we),
        .ra1(ra1),
        .ra2(ra2),
        .wa(wa),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2));

    always #5 clk = ~clk;

    task check_reads;
        input [4:0]  addr1, addr2;
        input [31:0] exp1, exp2;
        begin
            ra1 = addr1;
            ra2 = addr2;
            #1;
            if (rd1 !== exp1 || rd2 !== exp2) begin
                $display("FAIL: ra1=%0d (got 0x%08h, exp 0x%08h) | ra2=%0d (got 0x%08h, exp 0x%08h)",
                         addr1, rd1, exp1, addr2, rd2, exp2);
                errors = errors + 1;
            end
        end
    endtask

    task write_reg;
        input        en;
        input [4:0]  addr;
        input [31:0] data;
        begin
            @(negedge clk);
            we = en;
            wa = addr;
            wd = data;
            @(posedge clk);
            #1;
            we = 1'b0;
        end
    endtask

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        clk    = 1'b0;
        we     = 1'b0;
        ra1    = 5'd0;
        ra2    = 5'd0;
        wa     = 5'd0;
        wd     = 32'd0;
        errors = 0;

        // 1. x0 = 0 before any writes
        check_reads(5'd0, 5'd0, 32'h0000_0000, 32'h0000_0000);

        // 2. Write to x0 must be ignored
        write_reg(1'b1, 5'd0, 32'hdead_beef);
        check_reads(5'd0, 5'd0, 32'h0000_0000, 32'h0000_0000);

        // 3. Write to x1 and x31, then read both simultaneously
        write_reg(1'b1, 5'd1,  32'h1234_5678);
        write_reg(1'b1, 5'd31, 32'hcafe_babe);
        check_reads(5'd1, 5'd31, 32'h1234_5678, 32'hcafe_babe);

        // 4. Combinational read check
        check_reads(5'd31, 5'd1, 32'hcafe_babe, 32'h1234_5678);

        // 5. Write with we=0 must NOT overwrite x1
        write_reg(1'b0, 5'd1, 32'hffff_ffff);
        check_reads(5'd1, 5'd0, 32'h1234_5678, 32'h0000_0000);

        // 6. Overwrite x1 with we=1
        write_reg(1'b1, 5'd1, 32'ha5a5_5a5a);
        check_reads(5'd1, 5'd31, 32'ha5a5_5a5a, 32'hcafe_babe);

        if (errors == 0)
            $display("PASS: regfile_tb passed all tests.");
        else
            $display("FAIL: regfile_tb had %0d error(s).", errors);

        $finish;
    end
endmodule