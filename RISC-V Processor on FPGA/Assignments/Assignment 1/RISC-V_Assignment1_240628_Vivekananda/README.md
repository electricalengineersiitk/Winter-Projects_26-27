# Assignment 1 · Verilog fundamentals

## Q1 · Signed subtractor

Three signed bits represent `-4` to `+3`. The difference of two numbers in that range can be as large as `+7` or as small as `-7`. The design copies each sign bit to make four-bit operands, then calculates `a + (~b + 1)`. The output `difference` keeps the lower three bits. `overflow` is high when the full four-bit result differs from the sign extension of those three bits.

| First five waveform cases | A | B | Full difference | Three-bit signed output | Overflow |
| --- | ---: | ---: | ---: | ---: | ---: |
| A greater than B | 3 | 1 | 2 | 2 | 0 |
| A equal to B | -2 | -2 | 0 | 0 | 0 |
| A less than B | -3 | -1 | -2 | -2 | 0 |
| Positive overflow | 3 | -4 | 7 | -1 | 1 |
| Negative overflow | -4 | 3 | -7 | 1 | 1 |

The first five checks each take 5 ns. The testbench then checks all 64 possible signed input pairs, for 69 total checks.

Run these commands from this folder.

```sh
iverilog -g2012 -Wall -s subtractor_tb -o subtractor.vvp subtractor.v subtractor_tb.v
vvp ./subtractor.vvp
gtkwave subtractor.vcd
```

Add `a`, `b`, `difference`, `overflow`, and optionally `dut.exact_difference`. Zoom in to 0–25 ns to capture the five directed checks.

## Q2 · HDLBits

Each file is a complete `top_module` for its exercise. HDLBits supplies `mod_a` for the three hierarchy problems.

| Topic | Exercise files | What to look for |
| --- | --- | --- |
| Basics | `wire`, `wire4`, `notgate`, `andgate`, `norgate`, `xnorgate`, `wire_decl`, `7458` | Connect wires and join small gates into a larger circuit. |
| Vectors | `vector0`, `vector1`, `vector2`, `vectorgates` | Slice buses, reorder bytes, and see why bitwise OR has several output bits while logical OR produces one. |
| Module hierarchy | `module`, `module_pos`, `module_name` | Instantiate a child module. In the positional form, the child’s port order determines the connections. |
| Procedures | `alwaysblock1`, `always_if` | Implement combinational logic using both continuous assignments and `always @(*)`. Give each output a value for every input combination. |
| More features | `conditional`, `reduction` (optional) | Find a minimum with the ternary operator and compute even parity with reduction XOR. |

Use the exercise checklist to match each file to its HDLBits page, then capture the results in My Stats. [Exercise checklist](hdlbits/README.md)
