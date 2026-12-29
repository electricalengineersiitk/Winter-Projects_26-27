`timescale 1ns/1ps
module immgen_tb;
    reg [31:0] instr;
    wire [31:0] imm;
    immgen dut (.instr(instr), .imm(imm));

    // Encode an I-type instruction with a signed 12-bit immediate.
    function [31:0] make_i;
        input integer value;
        reg [11:0] v;
        begin v = value; make_i = {v, 5'd1, 3'b000, 5'd2, 7'b0010011}; end
    endfunction
    // Encode an LW instruction with a signed 12-bit immediate.
    function [31:0] make_lw;
        input integer value;
        reg [11:0] v;
        begin v = value; make_lw = {v, 5'd1, 3'b010, 5'd2, 7'b0000011}; end
    endfunction
    // Encode an S-type instruction with a signed 12-bit immediate.
    function [31:0] make_s;
        input integer value;
        reg [11:0] v;
        begin v = value; make_s = {v[11:5], 5'd1, 5'd2, 3'b010, v[4:0], 7'b0100011}; end
    endfunction
    // Encode a B-type instruction with a signed even 13-bit offset.
    function [31:0] make_b;
        input integer value;
        reg [12:0] v;
        begin v = value; make_b = {v[12], v[10:5], 5'd1, 5'd2, 3'b000, v[4:1], v[11], 7'b1100011}; end
    endfunction

    task check;
        input [31:0] instruction;
        input [31:0] expected;
        input [8*24-1:0] label_text;
        begin
            instr = instruction; #10;
            if (imm !== expected)
                $display("FAIL %0s: got %h expected %h", label_text, imm, expected);
            else
                $display("PASS %0s: imm=%h", label_text, imm);
        end
    endtask

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);
        check(make_i(15), 32'd15, "I positive");
        check(make_i(-8), -32'sd8, "I negative ADDI");
        check(make_lw(24), 32'd24, "I positive LW");
        check(make_s(20), 32'd20, "S positive");
        check(make_s(-12), -32'sd12, "S negative");
        check(make_b(16), 32'd16, "B positive");
        check(make_b(-16), -32'sd16, "B negative");
        check(32'h00000033, 32'd0, "unsupported opcode");
        instr = make_b(-16); #10;
        if (imm[0] !== 1'b0) $display("FAIL: B-type imm[0] is not zero");
        else $display("PASS: B-type imm[0] is zero");
        $finish;
    end
endmodule
