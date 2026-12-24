# Assignment 3: RISC-V Processor on FPGA / Core Modules

Each question has its own folder containing the design, the testbench, the compiled `.vvp`, the `.vcd` dump, GTKWave screenshots and a `.gtkw` layout file.
Every testbench checks its own results and prints PASS/FAIL for each case.

| Folder | Design | Testbench | Result |
|---|---|---|---|
| `Q1_ALU` | `alu.v` | `alu_tb.v` | 30 / 30 tests pass |
| `Q2_ImmGen` | `immgen.v` | `immgen_tb.v` | 22 / 22 tests pass |
| `Q3_RegFile` | `regfile.v` | `regfile_tb.v` | 19 / 19 checks pass |

## Build and run (from inside a question folder)

```bash
iverilog -o alu.vvp alu.v alu_tb.v
vvp alu.vvp
gtkwave alu.gtkw
```

(Replace `alu` with `immgen` or `regfile`.)

## Q1. 32-bit ALU

| alu_ctrl | Op | alu_ctrl | Op |
|---|---|---|---|
| 0000 | ADD | 0101 | SLL |
| 0001 | SUB | 0110 | SRL |
| 0010 | AND | 0111 | SRA |
| 0011 | OR | 1000 | SLT (signed) |
| 0100 | XOR | 1001 | SLTU (unsigned) |

Shifts use only `b[4:0]`. Unsupported codes give `result = 0`. `zero = (result == 0)`.

Required cases covered:
- all ten operations
- SUB with equal operands gives result 0 and zero = 1
- SRA on negative operands, e.g. `0x80000000 >>> 4 = 0xF8000000` and `-16 >>> 2 = -4`
- -1 vs +1: SLT gives 1 because -1 < 1 when signed, SLTU gives 0 because 0xFFFFFFFF > 1 when unsigned
- shift amounts 33 and 36 behave as 1 and 4
- codes 1010 and 1111 give 0

The screenshots are `gtkwave_alu_1.png` (ADD to SLL) and `gtkwave_alu_2.png` (SRL to unsupported).
The `op` row shows the operation name, and `result` is shown in both hex and signed decimal.

## Q2. Immediate generator

| Format | Opcode | Immediate |
|---|---|---|
| I (ADDI, LW) | 0010011, 0000011 | `{{20{i[31]}}, i[31:20]}` |
| S (SW) | 0100011 | `{{20{i[31]}}, i[31:25], i[11:7]}` |
| B (BEQ) | 1100011 | `{{19{i[31]}}, i[31], i[7], i[30:25], i[11:8], 1'b0}` |
| other | | 0 |

Each test is real RV32I machine code, such as `addi x1, x2, -1` or `beq x1, x2, -16`.
Each format is tested with positive and negative immediates, including its largest and smallest value.
For B-type, the testbench checks that `imm[0] = 0` for every case, and the `imm_bit0` row in the waveform stays low.
R-type, LUI, JAL and an invalid opcode all return 0.

## Q3. Register file

`regfile.v` is the register file from the Class 3 slides ("Register file in Verilog"), copied as given.
It has 32 registers of 32 bits, two combinational read ports, a write port that writes on the rising edge when `we = 1`, and `x0` hard-wired to 0.

Test steps (the `step` row in the waveform):
1. **WRITE**: write x1, x2, x5 and x31.
2. **READ 2 PORTS**: read two different registers at once, then the same register on both ports.
3. **COMB READ**: change the read addresses while `clk` stays high. The data follows immediately.
4. **WE=0**: hold `we = 0` with new data for two rising edges. x1 is unchanged.
5. **RISING EDGE**: set new data just after a rising edge. x5 does not change before the edge or on the falling edge, only on the next rising edge. A `wdata` change in the middle of the cycle also waits for the next rising edge.
6. **WRITE x0**: write 0xFFFFFFFF and 0x12345678 to x0. Both ports still read 0, and x1 is unaffected.
