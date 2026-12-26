`timescale 1ns/1ps
module immgen_tb;
    reg  [31:0] instr;
    wire [31:0] imm;
    integer errors = 0;

    immgen dut (.instr(instr), .imm(imm));

    task check(input [31:0] ins, input [31:0] exp);
        begin
            instr = ins;
            #10;
            if (imm === exp)
                $display("PASS instr=%h imm=%h (%0d)", ins, imm, $signed(imm));
            else begin
                $display("FAIL instr=%h imm=%h expected=%h", ins, imm, exp);
                errors = errors + 1;
            end
            if (ins[6:0] == 7'b1100011) begin
                if (imm[0] === 1'b0)
                    $display("PASS B-type imm[0]=0");
                else begin
                    $display("FAIL B-type imm[0]=%b", imm[0]);
                    errors = errors + 1;
                end
            end
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        check(32'h00500093, 32'd5);
        check(32'hFFB00093, -32'sd5);
        check(32'h0080A103, 32'd8);
        check(32'hFFC0A103, -32'sd4);
        check(32'h0020A623, 32'd12);
        check(32'hFE20AC23, -32'sd8);
        check(32'h00208863, 32'd16);
        check(32'hFE2088E3, -32'sd16);
        check(32'h002081B3, 32'd0);
        check(32'hFFFFFFB7, 32'd0);

        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("%0d TESTS FAILED", errors);
        $finish;
    end
endmodule
