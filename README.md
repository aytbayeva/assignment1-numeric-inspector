# Assignment 1: Numeric Data Inspector

## A. Project Overview

This project demonstrates basic x86-64 assembly using NASM Intel syntax. The program loads integer values of several sizes, copies them through registers into memory, performs arithmetic, and leaves the results available for inspection in the SASM debugger.

## B. Environment and Program Structure

The assignment environment is SASM configured for NASM and x64. The source file is `src/numeric_inspector.asm`.

- `.data` stores initialized values and the `MULTIPLIER equ 3` assembly-time constant.
- `.bss` reserves slots for copied values and calculation results.
- `.text` contains executable instructions. `global main` exports `main` as the entry point used by the SASM build setup. `xor eax, eax` sets the return code to zero before `ret`.
- Registers hold values the processor is actively using. Memory stores variables between operations. Brackets in instructions such as `mov r8, [first_number]` mean that the operand is in memory.
- RIP tracks the next instruction address. General-purpose registers hold data, addresses and intermediate values.

## C. Data Representation

Binary is base 2, decimal is base 10, and hexadecimal is base 16. One hexadecimal digit represents four bits. Decimal 42 is `00101010₂` and `0x2A`.

The values in this program include `word_value = 0x1234` (`0001001000110100₂`), `dword_value = 0x12345678` (`00010010001101000101011001111000₂`), and `qword_value = 0x1122334455667788` (`0001000100100010001100110100010001010101011001100111011110001000₂`). A byte contains 8 bits, a word 16 bits, a doubleword 32 bits, and a quadword 64 bits.

| Variable | Directive | Size | Initial value |
| --- | --- | ---: | --- |
| `byte_value` | `db` | 1 byte / 8 bits | `0x2A` |
| `word_value` | `dw` | 2 bytes / 16 bits | `0x1234` |
| `dword_value` | `dd` | 4 bytes / 32 bits | `0x12345678` |
| `qword_value` | `dq` | 8 bytes / 64 bits | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes / 64 bits | `125` |
| `second_number` | `dq` | 8 bytes / 64 bits | `8` |
| `signed_number` | `dq` | 8 bytes / 64 bits | `-37` |

`db`, `dw`, `dd` and `dq` reserve or initialize one byte, two bytes, four bytes and eight bytes per value. A variable has storage in memory. `MULTIPLIER equ 3` is substituted by NASM during assembly and reserves no runtime storage.

Unsigned integers use every bit for a non-negative value, while signed two's-complement integers use the top bit to distinguish negative values. To form a negative value at a fixed width, invert the positive value's bits and add one. For example, the 8-bit representation of `+37` is `00100101`. Inverting and adding one gives `11011011`, which is `-37` in 8-bit two's complement. Stored in a 64-bit `dq`, `-37` is `0xFFFFFFFFFFFFFFDB`. The 64-bit representation of `-29` is `0xFFFFFFFFFFFFFFE3`.

Little-endian ordering stores the least significant byte at the lowest address. The bytes of `qword_value`, from lowest to highest address, are `88 77 66 55 44 33 22 11`.

Registers are small storage locations inside the CPU that instructions use directly. Memory locations hold program data at addresses and can retain values between operations. `RIP` holds the address of the next instruction. General-purpose registers hold values and intermediate results, while some instructions also assign special roles to particular registers.

## D. Implementation and Results

`MOV` copies a value at the width specified by its operands. `MOVZX` copies a narrower unsigned value into a wider register and fills the new upper bits with zeros. For example, loading `byte_value` into `R8` with `MOVZX` preserves its value `0x2A` and clears the upper 56 bits. The dword load writes to `R10D`, which also clears the upper half of `R10` in x86-64.

`ADD`, `SUB` and two-operand `IMUL` perform arithmetic on register operands and place the result in the destination register. For unsigned `DIV`, the program prepares the dividend in `RDX:RAX`. Clearing `RDX` makes the dividend 125. The divisor is 8 in `R11`. After `DIV`, `RAX` contains the quotient 15 and `RDX` contains the remainder 5. The required signed operation is `signed_number` (-37) plus `second_number` (8), which should give -29. The current source needs to reload the divisor value before this addition because `RDX` contains the division remainder after `DIV`. Until that source correction is made and rerun in SASM, the signed result shown below is from the earlier debugger run and does not verify the current source.

| Operation | Memory result | Expected | Observed in SASM screenshot |
| --- | --- | ---: | ---: |
| `125 + 8` | `res_add` | 133 | 133 |
| `125 - 8` | `res_sub` | 117 | 117 |
| `125 * 8` | `res_mul` | 1000 | 1000 |
| `125 / 8` quotient | `res_quot` | 15 | 15 |
| `125 / 8` remainder | `res_rem` | 5 | 5 |
| `-37 + 8` | `res_signed` | -29 | -29 in the earlier SASM debugger capture |

The debugger captures show the arithmetic values `{133, 117, 1000, 15, 5, -29}` and the copied values `{0x2A, 0x1234, 0x12345678, 0x1122334455667788}` from the earlier source version. The signed result is not verified for the current source until the signed-addition block is corrected and rerun in SASM.

![SASM showing register state and arithmetic and copy results](docs/screenshots/registers-and-results.png)

![SASM source and register values during data loading](docs/screenshots/register-loads.png)

![SASM source at the arithmetic operations and final breakpoint](docs/screenshots/arithmetic-results.png)

## E. Instructions to Assemble and Run

1. Open `src/numeric_inspector.asm` in SASM.
2. In the build settings, select NASM and x64 mode.
3. Build the program, then start the debugger.
4. Step through the load and arithmetic instructions. Open the register and memory views to inspect the values.
5. Open the debugger's register and memory views, then inspect the saved variables and result variables. If entering GDB expressions, inspect one symbol at a time, for example `p/x saved_byte` or `p/d res_add`. Confirm the signed result by interpreting its 64-bit value as two's complement.

## F. Reflection

While stepping through the program, I saw that `MOVZX` makes the byte and word values safe to inspect in 64-bit registers because it fills the upper bits with zeros. I also saw how the same numeric value moves between memory and registers before an arithmetic instruction uses it.

The division step made the register roles easiest to see. `RAX` held the quotient and `RDX` held the remainder after `DIV`. Writing each instruction explicitly helped me understand what a high-level expression usually handles behind the scenes, including the operand width and where intermediate results are stored.
