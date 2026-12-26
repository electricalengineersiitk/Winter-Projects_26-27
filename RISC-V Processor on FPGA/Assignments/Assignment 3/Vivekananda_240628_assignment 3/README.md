# Assignment 3 · Core modules

Run each two-line compile and simulation block from the folder for that question. Add the signals listed below in GTKWave and use **Zoom Fit** to see the tests. The testbenches print `PASS` after every check has passed.

## Q1 · ALU

The ALU chooses an operation using the four-bit `alu_ctrl` from the assignment. An ALU control code is an internal hardware signal. It is separate from the opcode bits in an RV32I instruction.

| Control (hex) | Operation | Control (hex) | Operation |
| --- | --- | --- | --- |
| 0 | ADD | 5 | Shift left logical |
| 1 | SUB | 6 | Shift right logical |
| 2 | AND | 7 | Shift right arithmetic |
| 3 | OR | 8 | Signed less than |
| 4 | XOR | 9 | Unsigned less than |

`zero` is high whenever the result is zero. All six unused controls produce zero. The three shifts use only `b[4:0]`, so an operand of 33 shifts by one. For input `0x80000000`, SRL by one gives `0x40000000`, and SRA gives `0xc0000000` because it copies the sign bit. On the same bit patterns, `0xffffffff < 1` is true under signed comparison and false under unsigned comparison.

```sh
cd 01-alu
iverilog -g2012 -Wall -s alu_tb -o alu.vvp alu.v alu_tb.v
vvp ./alu.vvp
gtkwave alu.vcd
```

Add `case_number`, `alu_ctrl`, `a`, `b`, `result`, and `zero`. The testbench runs 23 checks. In cases 5, 11–12, and 14–15, look for equal-operand SUB, the right-shift comparison, and the signed-versus-unsigned comparison.

[Arithmetic waveform](01-alu/alu-arithmetic-waveform.png) · [Shifts and comparisons waveform](01-alu/alu-shifts-compares-waveform.png)

## Q2 · Immediate generator

An immediate is a value encoded directly inside an instruction. The immediate generator extracts those bits based on the seven-bit opcode, places them in numeric order, and copies the sign bit into the new high bits.

| Format | Example | Immediate bits from high to low |
| --- | --- | --- |
| I | ADDI, LW | `instr[31:20]` |
| S | SW | `instr[31:25]`, `instr[11:7]` |
| B | BEQ | `instr[31]`, `instr[7]`, `instr[30:25]`, `instr[11:8]`, `0` |

For example, the BEQ word `0xfe208ae3` decodes to a byte offset of `-12`. B-type instructions encode their offset in multiples of two bytes, so bit 0 is always zero. The immediate generator follows the starter code’s opcode-only dispatch. Instruction validation using the function fields belongs in the instruction decoder.

```sh
cd 02-immgen
iverilog -g2012 -Wall -s immgen_tb -o immgen.vvp immgen.v immgen_tb.v
vvp ./immgen.vvp
gtkwave immgen.vcd
```

Add `case_number`, `instr`, `opcode`, and `imm`. The testbench runs 12 checks. The first eight show positive and negative values for ADDI, LW, SW, and BEQ. Cases 9–10 check B-type bit placement and the most negative branch offset.

[Immediate generator waveform](02-immgen/immgen-waveform.png)

## Q3 · Register file

There are two read addresses and one write address. Each read port acts like a multiplexer that follows its address combinationally. It responds even if the clock is held still. The write port stores the input only on a rising edge, with write enable high and the address different from `x0`. Both ports return zero for `x0`.

The included `regfile.v` uses the class reference module. Its simulation initializes the registers to zero. [EEA Class 3 slides](https://github.com/electricalengineersiitk/Winter-Projects_26-27/blob/main/RISC-V%20Processor%20on%20FPGA/Resources/Class-3/RISC-V_Class2_Part2_and_Class3.pdf)

```sh
cd 03-regfile
iverilog -g2012 -Wall -s regfile_tb -o regfile.vvp regfile.v regfile_tb.v
vvp ./regfile.vvp
gtkwave regfile.vcd
```

Add `case_number`, `clk`, `we`, the three addresses, `wdata`, `rdata1`, and `rdata2`. The testbench performs eight checks. Watch the read values swap while the clock is high in case 3. Cases 4–6 show `0xfeedcafe` waiting through a falling edge and appearing at the next rising edge. Case 7 checks that write enable blocks a write, and case 8 checks that a write attempt to `x0` leaves both read ports at zero.

[Register file waveform](03-regfile/regfile-waveform.png)
