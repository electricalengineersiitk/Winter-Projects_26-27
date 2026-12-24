`timescale 1ns/1ns

module immgen_tb;
    reg  [31:0] ins;
    wire [31:0] imm;
    wire signed [31:0] imm_s = imm;
    wire lsb = imm[0];

    immgen dut (
        .ins(ins),
        .imm(imm)
    );

    initial begin
        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        $monitor("t=%0t | ins=%h | imm=%h (%0d) | bit0=%b",
                 $time, ins, imm, imm_s, lsb);

        
        ins = 32'h00A08293;
        #10;

        ins = 32'hFEC12603;
        #10;

        ins = 32'h0020A423;
        #10;

        ins = 32'hFF5B2C23;
        #10;

        ins = 32'h00208863;
        #10;

        ins = 32'hFE2080E3;
        #10;

        ins = 32'h002081B3;
        #10;

        $finish;
    end
endmodule
