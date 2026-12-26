
module immgen_tb;

    reg [31:0] instr;
    wire [31:0] imm;

    immgen dut (
        .instr(instr),
        .imm(imm)
    );

    
    task check;
        input [31:0] expected;
        begin
            if (imm === expected)
                $display("PASS: instr=%h imm=%h", instr, imm);
            else
                $display("FAIL: instr=%h imm=%h expected=%h",
                         instr, imm, expected);
        end
    endtask

    initial begin

        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        // I-type ADDI: positive immediate (+5)
        instr = {12'd5, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;
        check(32'd5);

        // I-type ADDI: negative immediate (-8)
        instr = {12'hFF8, 5'd1, 3'b000, 5'd2, 7'b0010011};
        #10;
        check(32'hFFFFFFF8);

        // I-type LW: positive immediate (+20)
        instr = {12'd20, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;
        check(32'd20);

        // I-type LW: negative immediate (-4)
        instr = {12'hFFC, 5'd1, 3'b010, 5'd2, 7'b0000011};
        #10;
        check(32'hFFFFFFFC);

        // S-type SW: positive immediate (+12)
        instr = {7'b0000000, 5'd2, 5'd1, 3'b010,
                 5'b01100, 7'b0100011};
        #10;
        check(32'd12);

        // S-type SW: negative immediate (-8)
        instr = {7'b1111111, 5'd2, 5'd1, 3'b010,
                 5'b11000, 7'b0100011};
        #10;
        check(32'hFFFFFFF8);

        // B-type BEQ: positive immediate (+16)
        instr = {1'b0, 6'b000000, 5'd2, 5'd1, 3'b000,
                 4'b1000, 1'b0, 7'b1100011};
        #10;
        check(32'd16);

        // B-type BEQ: negative immediate (-16)
        instr = {1'b1, 6'b111111, 5'd2, 5'd1, 3'b000,
                 4'b1000, 1'b1, 7'b1100011};
        #10;
        check(32'hFFFFFFF0);

        // Unsupported opcode
        instr = {25'd0, 7'b1111111};
        #10;
        check(32'd0);

        $finish;

    end

endmodule
