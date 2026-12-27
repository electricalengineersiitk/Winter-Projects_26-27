
`timescale 1ns/1ps

module immgen_tb;

    reg [31:0] instruction;
    wire [31:0] imm;

    immgen uut (
        .instruction(instruction),
        .imm(imm)
    );

    // Check the generated immediate
    task verify;
        input [31:0] expected;

        begin
            #10;

            if (imm !== expected) begin
                $display("FAIL: instruction=%h actual=%h expected=%h",
                         instruction, imm, expected);
            end
            else begin
                $display("PASS: instruction=%h immediate=%h",
                         instruction, imm);
            end
        end
    endtask

    // Test I-type instructions
    task test_i;
        input [11:0] value;
        input [6:0] opcode;
        input [2:0] funct3;

        begin
            instruction = {value, 5'd1, funct3, 5'd2, opcode};
            verify({{20{value[11]}}, value});
        end
    endtask

    // Test S-type instructions
    task test_s;
        input [11:0] value;

        begin
            instruction = {
                value[11:5], 5'd2, 5'd1,
                3'b010, value[4:0], 7'b0100011
            };

            verify({{20{value[11]}}, value});
        end
    endtask

    // Test B-type instructions
    task test_b;
        input [12:0] value;

        begin
            instruction = {
                value[12], value[10:5],
                5'd2, 5'd1, 3'b000,
                value[4:1], value[11], 7'b1100011
            };

            verify({{19{value[12]}}, value});

            // Check that bit 0 is always zero
            if (imm[0] == 1'b0)
                $display("PASS: B-type immediate bit 0 is zero");
            else
                $display("FAIL: B-type immediate bit 0 is not zero");
        end
    endtask

    initial begin

        $display("Starting Immediate Generator Testbench");

        // I-type: ADDI
        test_i(12'h00C, 7'b0010011, 3'b000); // +12
        test_i(12'hFF8, 7'b0010011, 3'b000); // -8

        // I-type: LW
        test_i(12'h014, 7'b0000011, 3'b010); // +20
        test_i(12'hFF4, 7'b0000011, 3'b010); // -12

        // S-type: SW
        test_s(12'h014); // +20
        test_s(12'hFF4); // -12

        // B-type: BEQ
        test_b(13'h010);  // +16
        test_b(13'h1FF0); // -16

        // Unsupported opcode
        instruction = 32'h0000007F;
        verify(32'b0);

        // Unsupported branch funct3 (not BEQ)
        instruction = 32'h00001063;
        verify(32'b0);

        $display("Immediate Generator Testbench Completed");

        $finish;

    end

endmodule
