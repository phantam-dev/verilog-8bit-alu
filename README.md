# 4-bit ALU in Verilog

A 4-bit Arithmetic Logic Unit (ALU) designed and verified in Verilog HDL, supporting 6 operations with Zero and Carry/Overflow flags. Built from scratch using structural design (custom Full Adder, Ripple Carry Adder) rather than relying on Verilog's built-in `+` operator, to demonstrate understanding of digital logic fundamentals.

## Features
- 4-bit addition and subtraction (two's complement, single adder reused via B-inversion technique)
- Bitwise AND, OR, XOR, NOT operations
- Zero flag and Carry/Overflow flag outputs
- Fully simulated and verified with edge-case testing (overflow, borrow, zero result)

## Architecture
      A[3:0]   B[3:0]
         |        |
         v        v
 +-----------+  +------------------+
 | Adder/Sub |  |   Logic Unit     |
 | (4x Full  |  | AND/OR/XOR/NOT   |
 |  Adder)   |  |                  |
 +-----------+  +------------------+
       |                |
       +--------+-------+
                v
        Mux (case by Opcode)
                |
                v
     Result[3:0], Zero, Cout
     
## Opcode Table

| Opcode | Operation | Description |
|--------|-----------|-------------|
| 000    | A + B     | Addition |
| 001    | A - B     | Subtraction (two's complement) |
| 010    | A AND B   | Bitwise AND |
| 011    | A OR B    | Bitwise OR |
| 100    | A XOR B   | Bitwise XOR |
| 101    | NOT A     | Bitwise NOT |

## Design Highlight

Instead of building separate adder and subtractor circuits, this design reuses a single 4-bit Ripple Carry Adder for both operations:
- `B` is conditionally inverted using `B XOR Opcode[0]` (replication operator `{4{sub}}`)
- `Opcode[0]` is fed directly into the adder's Carry-in, implementing the "+1" step of two's complement subtraction

This is the same technique used in real ALU designs to minimize hardware.

## File Structure

src/alu_4bit.sv - All design modules (full_adder, addsub_4bit, logic_unit, alu_4bit)
testbench/tb_alu_4bit.sv - Testbench with edge-case coverage

## How to Run

1. Open [EDA Playground](https://www.edaplayground.com/)
2. Paste `src/alu_4bit.sv` into the Design panel
3. Paste `testbench/tb_alu_4bit.sv` into the Testbench panel
4. Select **Icarus Verilog** as the simulator
5. Click **Run**

## Sample Simulation Output

A=0101 B=0011 Opcode=000 | Result=1000 (Zero=0, Cout=0) // 5+3=8
A=0101 B=0011 Opcode=001 | Result=0010 (Zero=0, Cout=1) // 5-3=2
A=0101 B=0101 Opcode=001 | Result=0000 (Zero=1, Cout=1) // 5-5=0
A=1111 B=0001 Opcode=000 | Result=0000 (Zero=1, Cout=1) // 15+1 overflow
A=0010 B=0101 Opcode=001 | Result=1101 (Zero=0, Cout=0) // 2-5 borrow

## Author

Phan Thanh Tam — Student, FPT University Ho Chi Minh City
