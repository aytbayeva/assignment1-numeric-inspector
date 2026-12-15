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

Unsigned integers represent zero and positive values. Signed two's-complement integers use the high bit as a sign bit and represent negative values by inverting the positive value's bits and adding one. In 64 bits, `-37` is `0xFFFFFFFFFFFFFFDB`, while `-29` is `0xFFFFFFFFFFFFFFE3`.

Little-endian ordering stores the least significant byte at the lowest address. The bytes of `qword_value`, from lowest to highest address, are `88 77 66 55 44 33 22 11`.

## D. Implementation and Results

`MOV` transfers values using the operand width. `MOVZX` loads a byte or word and fills the upper bits of the destination with zeros. The dword load writes to `R10D`, which also clears the upper half of `R10` in x86-64. `ADD`, `SUB` and `IMUL` perform the arithmetic in registers. Before unsigned `DIV`, the program clears `RDX` so `RDX:RAX` contains the dividend. `DIV` returns the quotient in `RAX` and remainder in `RDX`.

| Operation | Memory result | Expected | Observed in SASM screenshot |
| --- | --- | ---: | ---: |
| `125 + 8` | `res_add` | 133 | 133 |
| `125 - 8` | `res_sub` | 117 | 117 |
| `125 * 8` | `res_mul` | 1000 | 1000 |
| `125 / 8` quotient | `res_quot` | 15 | 15 |
| `125 / 8` remainder | `res_rem` | 5 | 5 |
| `-37 + 8` | `res_signed` | -29 | -29 |

The SASM debugger output shows all six arithmetic values together and the four copied data values. The other captures show the loaded register values and instruction sequence.

![SASM showing register state and arithmetic and copy results](docs/screenshots/registers-and-results.png)

![SASM source and register values during data loading](docs/screenshots/register-loads.png)

![SASM source at the arithmetic operations and final breakpoint](docs/screenshots/arithmetic-results.png)

## E. Instructions to Assemble and Run

1. Open `src/numeric_inspector.asm` in SASM.
2. In the build settings, select NASM and x64 mode.
3. Build the program, then start the debugger.
4. Step through the load and arithmetic instructions. Open the register and memory views to inspect the values.
5. In the GDB command area, the saved values can be checked with `p/x {(long)saved_byte, (long)saved_word, (long)saved_dword, (long)saved_qword, (long)saved_first, (long)saved_second}`. Check the results with `p/d {(long)res_add, (long)res_sub, (long)res_mul, (long)res_quot, (long)res_rem, (long)res_signed}`.

## F. Reflection

While stepping through the program, I saw that `MOVZX` makes the byte and word values safe to inspect in 64-bit registers because it fills the upper bits with zeros. I also saw how the same numeric value moves between memory and registers before an arithmetic instruction uses it.

The division step made the register roles easiest to see. `RAX` held the quotient and `RDX` held the remainder after `DIV`. Writing each instruction explicitly helped me understand what a high-level expression usually handles behind the scenes, including the operand width and where intermediate results are stored.
