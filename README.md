# Assignment 1: Numeric Data Inspector

## A. Project Overview

This project is a small NASM program for exploring how integer values are stored and used in an x86-64 computer. It copies values through registers, saves them in memory, and performs basic arithmetic. I inspect the results in the SASM debugger instead of printing them to the console, as the assignment requests.

## B. Environment and Program Structure

The program is written in NASM Intel syntax for x86-64 and is intended to be opened in SASM.

The `.data` section contains the starting values. The `.bss` section reserves space for copied values and calculation results. The `.text` section contains the instructions. `global main` makes the `main` label available to the linker used by the SASM build setup. The program returns zero in `EAX` before `ret`.

Registers are small storage locations inside the processor. Instructions use them to hold values during calculations. Memory holds the program's variables and saved results. `RIP` keeps track of the next instruction to run.

## C. Data Representation

Binary uses the digits 0 and 1, decimal uses 0 through 9, and hexadecimal uses 0 through F. One hexadecimal digit represents four binary bits. Decimal 42 is `101010` in binary, `00101010` as an 8-bit value, and `0x2A` in hexadecimal.

| Variable | Directive | Size | Initial value |
| --- | --- | --- | --- |
| `byte_value` | `db` | 1 byte, 8 bits | `0x2A` |
| `word_value` | `dw` | 2 bytes, 16 bits | `0x1234` |
| `dword_value` | `dd` | 4 bytes, 32 bits | `0x12345678` |
| `qword_value` | `dq` | 8 bytes, 64 bits | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes, 64 bits | `125` (`0x7D`) |
| `second_number` | `dq` | 8 bytes, 64 bits | `8` (`0x08`) |
| `signed_number` | `dq` | 8 bytes, 64 bits | `-37` (`0xFFFFFFFFFFFFFFDB`) |

`db`, `dw`, `dd` and `dq` define byte, word, doubleword and quadword values. A variable occupies memory. `MULTIPLIER equ 3` is an assembly-time constant, so it does not reserve runtime storage.

An unsigned integer represents zero and positive values. A signed two's-complement integer can also represent negative values. To form a negative value, invert its bits at the chosen width and add one. For example, 8-bit `+37` is `00100101`, so `-37` is `11011011`. At 64 bits, `-37` is `0xFFFFFFFFFFFFFFDB`, and `-29` is `0xFFFFFFFFFFFFFFE3`.

x86-64 stores multi-byte values in little-endian order. The least significant byte is at the lowest address. For `qword_value`, the bytes from lowest to highest address are `88 77 66 55 44 33 22 11`.

## D. Implementation and Results

`MOV` copies a value using the operand width. `MOVZX` loads a smaller unsigned value into a wider register and fills the new upper bits with zero. The program uses it for the byte and word. Writing `ECX` while loading the doubleword also clears the upper half of `RCX` in x86-64.

`ADD`, `SUB` and `IMUL` calculate the sum, difference and product. For unsigned `DIV`, `RDX:RAX` holds the dividend. The code clears `RDX`, loads 125 into `RAX`, and divides by 8. The quotient is returned in `RAX` and the remainder in `RDX`. For the signed calculation, the program loads -37 and adds 8, then stores the two's-complement result.

| Calculation | Result in memory | Expected | Debugger value shown in the supplied screenshots |
| --- | --- | ---: | ---: |
| `125 + 8` | `res_add` | 133 | 133 |
| `125 - 8` | `res_sub` | 117 | 117 |
| `125 * 8` | `res_mul` | 1000 | 1000 |
| `125 / 8`, quotient | `res_quot` | 15 | 15 |
| `125 / 8`, remainder | `res_rem` | 5 | 5 |
| `-37 + 8` | `res_signed` | -29 | -29 |

The screenshots show the debugger values for the calculations and the saved copies of the byte, word, doubleword and quadword. The code uses `RAX` and `RBX` for the byte and word loads, `ECX` for the doubleword, and `RDX` for the quadword, as shown in SASM. The images show the result values from a SASM debugger run.

![SASM debugger with saved values and results](docs/screenshots/registers-and-results.png)

![SASM data-loading instructions and registers](docs/screenshots/register-loads.png)

![SASM arithmetic instructions and debugger results](docs/screenshots/arithmetic-results.png)

## E. Assemble and Run in SASM

1. Open `src/numeric_inspector.asm` in SASM.
2. In **Settings → Build**, select **NASM** and **x64** mode.
3. Build the program, then start the debugger.
4. Open the register and memory views and inspect the saved variables and result variables while stepping through the instructions.
5. Confirm the values against the table above. For a negative result, `0xFFFFFFFFFFFFFFE3` represents `-29` as a 64-bit two's-complement integer.

## F. Reflection

I learned that the register size and the instruction used to load a value matter. `MOVZX` was needed for the byte and word values, while writing to `ECX` automatically cleared the top half of `RCX`. This made it easier to see how a value changes as it moves from memory into a register and back.

Division took extra care because it uses `RDX:RAX` for the dividend and returns its two results in different registers. In a higher-level language, those details are hidden. In assembly, I had to choose the registers and keep track of each value myself.
