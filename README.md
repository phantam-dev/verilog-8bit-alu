# 8-bit ALU in Verilog

An 8-bit Arithmetic Logic Unit (ALU) designed and verified in Verilog HDL, supporting 8 operations with Zero, Carry, Negative, and Overflow flags. Built from scratch using structural design (custom Full Adder, generate-based Ripple Carry Adder) rather than relying on Verilog's built-in `+` operator, to demonstrate understanding of digital logic fundamentals.

## Features
- 8-bit addition and subtraction (two's complement, single adder reused via B-inversion technique, built with `generate`/`genvar`)
- Bitwise AND, OR, XOR, NOT operations
- Logical Shift Left / Shift Right
- Zero, Carry (unsigned overflow), Negative, and Overflow (signed overflow) flags
- Fully simulated and verified with edge-case testing (unsigned overflow, borrow, signed overflow, zero result)

## Opcode Table

| Opcode | Operation | Description |
|--------|-----------|-------------|
| 000    | A + B     | Addition |
| 001    | A - B     | Subtraction (two's complement) |
| 010    | A AND B   | Bitwise AND |
| 011    | A OR B    | Bitwise OR |
| 100    | A XOR B   | Bitwise XOR |
| 101    | NOT A     | Bitwise NOT |
| 110    | A << 1    | Shift Left |
| 111    | A >> 1    | Shift Right |

## Design Highlights

**Reused adder for add/subtract:** `B` is conditionally inverted using `B XOR Opcode[0]`, and `Opcode[0]` feeds directly into the adder's Carry-in — implementing two's complement subtraction with a single adder instead of separate hardware.

**Scalable structure with `generate`:** The 8-bit Ripple Carry Adder is built using a `generate`/`genvar` loop instead of manually instantiating 8 Full Adders, making it straightforward to extend to 16-bit or 32-bit.

**Carry vs Overflow — correctly distinguished:** Carry reflects unsigned overflow; Overflow reflects signed (two's complement) overflow. These are independent flags — verified with two opposite test cases:
- `127 + 1` → Overflow=1, Carry=0 (signed overflow, no unsigned overflow)
- `255 + 1` (i.e. `-1 + 1`) → Overflow=0, Carry=1 (unsigned overflow, no signed overflow)

## File Structure
src/alu_8bit.sv - All design modules (full_adder, addsub_8bit, logic_unit, shift_unit, alu_8bit)
src/testbench/tb_alu_8bit.sv - Testbench with edge-case coverage

## How to Run
1. Open [EDA Playground](https://www.edaplayground.com/)
2. Paste the design file into the Design panel
3. Paste the testbench file into the Testbench panel
4. Select **Icarus Verilog** as the simulator
5. Click **Run**

## Author
Phan Thành Tâm — Student, FPT University Ho Chi Minh City
