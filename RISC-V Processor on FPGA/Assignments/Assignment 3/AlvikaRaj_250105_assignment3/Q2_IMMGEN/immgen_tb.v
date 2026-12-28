module immgen_tb;

reg [31:0] instr;
wire [31:0] imm;

immgen dut (
.instr(instr),
.imm(imm)
);

task check;
input [31:0] instruction;
input [31:0] expected;

begin
instr = instruction;
#10;

if (imm !== expected)
$display("FAIL instr=%h imm=%h expected=%h",
instruction, imm, expected);
else
$display("PASS instr=%h imm=%h",
instruction, imm);
end
endtask

initial begin

$dumpfile("immgen.vcd");
$dumpvars(0, immgen_tb);

// I-type positive and negative
check(32'h00C00093, 32'd12);
check(32'hFFC00093, 32'hFFFFFFFC);

// LW positive and negative
check(32'h01402083, 32'd20);
check(32'hFF802083, 32'hFFFFFFF8);

// S-type positive and negative
check(32'h01002823, 32'd16);
check(32'hFEA02A23, 32'hFFFFFFF4);

// B-type positive and negative
check(32'h00000863, 32'd16);
check(32'hFE0008E3, 32'hFFFFFFF0);

// Unsupported opcode
check(32'h00000037, 32'd0);

#10;
$finish;

end

endmodule