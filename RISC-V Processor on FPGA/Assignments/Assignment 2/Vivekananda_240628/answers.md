# Assignment 2 · RISC-V processor basics

Vivekananda · IITK roll number 240628

[Answer sheet PDF](answer-sheet.pdf) · [Answer sheet image](answer-sheet.png)

| Question | Answer | Reason |
| --- | --- | --- |
| 1 | **B · Fetch, Decode, Execute** | Fetch reads the instruction, decode interprets it, and execute performs the selected operation. |
| 2 | **D · IF → ID → EX → MEM → WB** | This is the usual five-stage teaching model. IF fetches, ID decodes, EX computes, MEM accesses data memory when needed, and WB updates the destination register when needed. |
| 3 | **A · Instruction address** | The PC supplies the address of the instruction to fetch in the current fetch step. The next-PC logic computes the value to load into it for the following fetch. |
| 4 | **C · Separate instruction and data memories** | Harvard architecture gives instruction fetch and data access separate storage and paths. |
| 5 | **B · Instructions and data share a single bus** | In the shared-bus model in the quiz, a data access can compete with instruction fetch for the same path. |
| 6 | **D · B-type** | Conditional branches such as BEQ and BNE use the B-type immediate encoding. |
| 7 | **A · SRLI** | Shift Right Logical Immediate shifts bits right and fills the vacated positions with zeros. |
| 8 | **C · Control Unit** | It selects the ALU operation, enables writes, and selects routes through the datapath. |
| 9 | **B · Identify the operation and registers** | The decoder reads the opcode and function fields and extracts register indices from the instruction word. |
| 10 | **D · Widen while preserving sign** | Copying the original top bit into the new high bits preserves the value of a signed two’s-complement immediate. |
| 11 | **A · EX calculates 12, WB stores it in x3** | x1 and x2 supply operands 7 and 5. The register named first is the destination. |
| 12 | **C · 108** | Each 32-bit RV32I instruction occupies four bytes. Two sequential steps advance the byte address from 100 to 104 to 108. |
| 13 | **B · Harvard, because it has separate paths** | Instruction fetch and a data read can use the two paths simultaneously. |
| 14 | **D · Write Back** | Since the memory read succeeded, check whether writeback selects memory data, uses the intended destination, and asserts the register write enable. |
| 15 | **A · Sign Extend** | A negative ADDI immediate needs ones in the new high bits to keep its signed value. |
