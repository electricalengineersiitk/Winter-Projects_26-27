### Review of Verilog 
### Brief Intro
A digital circuit is a box with *input ports* and *output ports*. Verilog is a Hardware Description Language (**HDL**) used to describe that box.

```
Behavioral description  --Synthesis-->  Gate-level netlist  --Place & Route-->  Layout
   (Verilog / VHDL)
```
*Why HDL?*
-> Hardware is **parallel / concurrent**, so everything runs at the same time, unlike normal software. And you can describe the circuit at different levels (behavior, gates, connected modules).

**Synthesizable vs non-synthesizable**
- *Synthesizable*: can become real hardware (`assign`, `always`, gates, `if/case`).
- *Non-synthesizable*: only for simulation and testing (`initial`, `#delay`, `$display`, `$finish`, `real`, `time`).


### Modules

Every design is built from modules.

```verilog
module inverter (x, y); 
    input  x;             
    output y;             
    assign y = ~x;        
endmodule
```

Comments:
- // one-line comment
- /* multi-line 
comment (cannot be nested) */


### Value Set

| Value | Meaning                          |  
|-------|----------------------------------|
| `0`   | Logic zero / false               |
| `1`   | Logic one / true                 |
| `x`   | Unknown                          |
| `z`   | High impedance (floating)        |

**Number format convention:** `<bit-width>'<base><value>`

```verilog
4'b1010 // 4 bit bin val 
8'hFF // 8 bit hex val
1'b0   //1 bit 0
```


### Nets

| Type  | Driven using            | Used for                         |
|-------|-------------------------|----------------------------------|
| `wire` | `assign` or a port/gate | Combinational circuits           |
| `reg`  | `always` / `initial`    | Combinational *or* sequential    |

> `wire` is like a plain connection. `reg` holds a value inside procedural blocks (`always`). A `reg` does **not** always mean a flip-flop; it depends on how you use it.

- ### Single-bit (scalar)

```verilog
wire a;          
wire b, c;       
reg  clock;      
```

- ### Multi-bit (vectors)

```verilog
wire [7:0]  bus;   
wire [31:0] busA, busB;
reg  [3:0]  count; 
```

`[7:0]` means bit 7 is the MSB and bit 0 is the LSB.

```verilog
bus[0]    
bus[3:0] 
```

**Other types**

```verilog
integer i;       
real r;          
parameter N = 4; //sim only 
```

### Operators

Use `x = 4'b1010`, `y = 4'b1101` for the examples.

- **Bitwise (works bit by bit, gives a vector)**

| Operator | Meaning | Example      | Result   |
|----------|---------|--------------|----------|
| `~`      | NOT     | `~x`         | `0101`   |
| `&`      | AND     | `x & y`      | `1000`   |
| `\|`     | OR      | `x \| y`     | `1111`   |
| `^`      | XOR     | `x ^ y`      | `0111`   |
| `~^`     | XNOR    | `x ~^ y`     | `1000`   |

- **Logical (gives a 1-bit true/false)**

```verilog
A = 3; B = 0;
A && B  
A || B    
!A     
```

> **Bitwise vs logical:** `a | b` works on every bit, `a || b` just asks "is either one non-zero?"

### Reduction (one vector in, 1 bit out)

```verilog
x = 4'b1010;
&x    // 0
|x    // 1
^x    // 0 
```

### Arithmetic

```verilog
a + b    a - b    a * b    a / b    a % b    a ** b
```

### Shift

```verilog
x = 4'b1100;
x >> 1   // 0110 (r-shift)
x << 1   // 1000  (l-shift)
```

### Concatenation `{ }`

```verilog
b = 2'b00; c = 2'b10;
y = {b, c};          // 4'b0010
y = {1'b1, b, c};    // 5'b10010
```

### Conditional (ternary)

```verilog
assign out = sel ? in1 : in0;
```

### Relational and equality

```verilog
a > b    a < b    a >= b    a <= b
a == b   a != b            // logical equality (x/z gives x)
```


## Signal Assignment

 **(a) `assign` for `wire` (continuous assignment)**

```verilog
module async_inverter (x, y);
    input  x;
    output y;
    assign y = ~x;
endmodule
```

**(b) `always @(*)` for `reg` (procedural assignment)**

```verilog
module async_inverter (x, y);
    input x;
    output reg y;
    always @(*) begin
        y = ~x;
    end
endmodule
```

`@(*)` means "re-run whenever any input changes". It is used for combinational logic.

### Blocking vs non-blocking

| Type         | Symbol | Use in                  |
|--------------|--------|-------------------------|
| Blocking     | `=`    | Combinational `always @(*)` |
| Non-blocking | `<=`   | Sequential (clocked) `always @(posedge clk)` |

## Logic Gate Construction

**Using built-in gate primitives**

Format: `gate_type instance_name (output, input1, input2, ...);`

```verilog
module gates (a, b, y_and, y_or, y_nand, y_nor, y_xor, y_xnor, y_not);
    input  a, b;
    output y_and, y_or, y_nand, y_nor, y_xor, y_xnor, y_not;

    and  g1 (y_and,  a, b);
    or   g2 (y_or,   a, b);
    nand g3 (y_nand, a, b);
    nor  g4 (y_nor,  a, b);
    xor  g5 (y_xor,  a, b);
    xnor g6 (y_xnor, a, b);
    not  g7 (y_not,  a);
endmodule
```

> The **output comes first** in the port list of a gate primitive. Gates can take more than 2 inputs, e.g. `and g (out, a, b, c);`

**Using `assign` (dataflow style)**

```verilog
module gates_df (a, b, y_and, y_or, y_xor, y_not);
    input  a, b;
    output y_and, y_or, y_xor, y_not;

    assign y_and = a & b;
    assign y_or  = a | b;
    assign y_xor = a ^ b;
    assign y_not = ~a;
endmodule
```

**Using multi-bit vectors**

```verilog
module and4 (a, b, y);
    input  [3:0] a, b;
    output [3:0] y;
    assign y = a & b;     // 4 AND gates in parallel
endmodule
```


### Multiplexer (MUX)

A 2:1 MUX: if `s == 0` then `Y = I0`, if `s == 1` then `Y = I1`.

**case 1: `assign` with a boolean equation (Y is a `wire`)**

**case 2: `always` with `if-else` (Y is a `reg`)**

```verilog
module mux (I1, I0, s, Y);
    input  I1, I0, s;
    output reg Y;

    always @(*) begin
        if (s == 0)
            Y = I0;
        else
            Y = I1;
    end
endmodule
```

**`always` with `case` (Y is a `reg`)**

```verilog
always @(*) begin
    case (s)
        0: Y = I0;
        1: Y = I1;
    endcase
end
```

### 4:1 MUX (multi-bit select)

```verilog
module mux4 (I, s, Y);
    input  [3:0] I;      // I[0] to I[3]
    input  [1:0] s;      // 2-bit select
    output reg Y;

    always @(*) begin
        case (s)
            2'b00: Y = I[0];
            2'b01: Y = I[1];
            2'b10: Y = I[2];
            2'b11: Y = I[3];
        endcase
    end
endmodule
```
## Half Adder

Adds two 1-bit numbers.

| a | b | sum | carry |
|---|---|-----|-------|
| 0 | 0 | 0   | 0     |
| 0 | 1 | 1   | 0     |
| 1 | 0 | 1   | 0     |
| 1 | 1 | 0   | 1     |

`sum = a ^ b`, `carry = a & b`

### Dataflow

```verilog
module half_adder (a, b, sum, carry);
    input  a, b;
    output sum, carry;
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule
```

### Gate level

```verilog
module half_adder_gl (a, b, sum, carry);
    input  a, b;
    output sum, carry;
    xor g1 (sum,   a, b);
    and g2 (carry, a, b);
endmodule
```

## Full Adder

Adds three 1-bit inputs: `a`, `b` and carry-in `c`.

`sum = a ^ b ^ c`
`cy  = (a & b) | (b & c) | (c & a)`

### Dataflow

```verilog
module full_adder (a, b, c, sum, cy);
    input  a, b, c;
    output sum, cy;
    assign sum = a ^ b ^ c;
    assign cy  = (a & b) | (b & c) | (c & a);
endmodule
```

### Behavioral (using `+` and concatenation)

```verilog
module full_adder_beh (a, b, c, sum, cy);
    input  a, b, c;
    output reg sum, cy;
    always @(*) begin
        {cy, sum} = a + b + c;    // 2-bit result split into carry and sum
    end
endmodule
```

### Structural: full adder built from two half adders

```verilog
module full_adder_struct (a, b, c, sum, cy);
    input  a, b, c;
    output sum, cy;
    wire s1, c1, c2;

    half_adder ha1 (a,  b, s1,  c1);   // first half adder
    half_adder ha2 (s1, c, sum, c2);   // second half adder
    or         g1  (cy, c1, c2);       // combine the carries
endmodule
```


### 4-bit Adder (Cascading Full Adders)

An n-bit adder is n full adders connected in a chain: the carry-out of one feeds the carry-in of the next.

### Structural (module instances)

```verilog
module add4 (s, cy4, x, y);
    input  [3:0] x, y;
    output [3:0] s;
    output       cy4;
    wire   [2:0] cy_out;

    full_adder B0 (x[0], y[0], 1'b0,      s[0], cy_out[0]);
    full_adder B1 (x[1], y[1], cy_out[0], s[1], cy_out[1]);
    full_adder B2 (x[2], y[2], cy_out[1], s[2], cy_out[2]);
    full_adder B3 (x[3], y[3], cy_out[2], s[3], cy4);
endmodule
```

Port order for `full_adder` here is `(a, b, c, sum, cy)`.

### Behavioral (one line)

```verilog
module add4_beh (s, cy4, x, y);
    input  [3:0] x, y;
    output reg [3:0] s;
    output reg       cy4;
    always @(*) begin
        {cy4, s} = x + y;     // 5-bit result: carry + 4-bit sum
    end
endmodule
```

### D Flip-Flop (Sequential Circuit)

Output `Q` takes the value of `D` only on the clock edge, and holds its old value otherwise.

```verilog
// Triggers on the rising edge
module dff (D, clk, Q);
    input D, clk;
    output reg Q;
    always @(posedge clk) begin
        Q <= D;              // non-blocking assignment
    end
endmodule
```

For the falling edge use `always @(negedge clk)`.

With an asynchronous reset:

```verilog
always @(posedge clk or posedge rst) begin
    if (rst)
        Q <= 0;
    else
        Q <= D;
end
```

### Testbench Basics (simulation only)

A testbench has no ports. It drives the inputs and watches the outputs.

```verilog
module tb_full_adder;
    reg  a, b, c;            // inputs are reg
    wire sum, cy;            // outputs are wire

    full_adder uut (a, b, c, sum, cy);   // unit under test

    initial begin
        $monitor("%0t: a=%b b=%b c=%b | sum=%b cy=%b", $time, a, b, c, sum, cy);
        a=0; b=0; c=0;
        #10 a=0; b=0; c=1;
        #10 a=0; b=1; c=0;
        #10 a=0; b=1; c=1;
        #10 a=1; b=0; c=0;
        #10 a=1; b=0; c=1;
        #10 a=1; b=1; c=0;
        #10 a=1; b=1; c=1;
        #10 $finish;
    end
endmodule
```

| Task       | Purpose                                              |
|------------|------------------------------------------------------|
| `$display` | Print once, when the line runs                       |
| `$monitor` | Print every time a monitored signal changes          |
| `$finish`  | End the simulation                                   |
| `#10`      | Wait 10 time units (not synthesizable)               |

**Tools:** Icarus Verilog, Vivado


## Creating the VVP file 

just call the following in your terminal to create a vvp file and upload it.
```bash
    iverilog -o {output_file.vvp} {your_testbench.v} {your_module.v}
    vvp {output_file.vvp}
```
**NOTE** :- make sure you have this before your testcases in testbench. 
```verilog
 $dumpfile("generated.vcd");
```

## Summary

| Task                              | Use                                      |
|-----------------------------------|------------------------------------------|
| Simple connection / equation      | `wire` + `assign`                        |
| `if` / `case` / loops             | `reg` + `always @(*)`                    |
| Clocked storage (flip-flop)       | `reg` + `always @(posedge clk)` with `<=` |
| Combinational `always`            | blocking `=`                             |
| Sequential `always`               | non-blocking `<=`                        |
| Connect sub-modules               | instantiate: `module_name inst (ports);` |
| Built-in gates                    | `and`, `or`, `not`, `nand`, `nor`, `xor`, `xnor` (output first) |
| Avoid in real hardware            | `initial`, `#delay`, `$display`, `$finish`, `real` |



