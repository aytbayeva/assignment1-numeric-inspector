# Assignment 1: Numeric Data Inspector

## A. Project Overview

This project is a small NASM program for exploring how integer values are stored and used in an x86-64 computer. It copies values through registers, saves them in memory, and performs basic arithmetic. I inspect the results in the SASM debugger instead of printing them to the console, as the assignment requests.

## B. Environment and Program Structure

The program is written in NASM Intel syntax for x86-64 and is intended to be opened in SASM.

The .data section contains the starting values. The .bss section reserves space for copied values and calculation results. The .text section contains the instructions. global main makes the main label available to the linker used by the SASM build setup. SASM's build setup starts the program through the C runtime, which calls main; _start is normally used as the entry point in programs that start without that runtime. Before returning, xor eax, eax sets the return value to zero, which tells the runtime that the program finished successfully.

Registers are small, fast storage locations inside the processor. Instructions use them for values and intermediate results; the variables and saved results in this program live in memory. An instruction can use a register directly, or use brackets such as [first_number] to read a value from memory. The CPU's RIP register points to the next instruction. It advances as instructions run, or changes when the program jumps or calls another function. General-purpose registers such as RAX, RBX and RCX hold data, addresses and calculation results as the instructions need them.

## C. Data Representation

Binary uses the digits 0 and 1, decimal uses 0 through 9, and hexadecimal uses 0 through F. One hexadecimal digit represents four binary bits. Decimal 42 is 101010 in binary, 00101010 as an 8-bit value, and 0x2A in hexadecimal.

| Variable | Directive | Size | Initial value |
| --- | --- | --- | --- |
| byte_value | db | 1 byte, 8 bits | 0x2A |
| word_value | dw | 2 bytes, 16 bits | 0x1234 |
| dword_value | dd | 4 bytes, 32 bits | 0x12345678 |
| qword_value | dq | 8 bytes, 64 bits | 0x1122334455667788 |
| first_number | dq | 8 bytes, 64 bits | 125 (0x7D) |
| second_number | dq | 8 bytes, 64 bits | 8 (0x08) |
| signed_number | dq | 8 bytes, 64 bits | -37 (0xFFFFFFFFFFFFFFDB) |

In binary, 125 is 1111101 (or 01111101 written as an 8-bit value), and 8 is 1000 (or 00001000 as an 8-bit value).

The directives db, dw, dd and dq define byte, word, doubleword and quadword values. A variable occupies memory. MULTIPLIER equ 3 is an assembly-time constant, so it does not reserve runtime storage.

An unsigned integer represents zero and positive values. A signed two's-complement integer can also represent negative values. To form a negative value, invert its bits at the chosen width and add one. For example, 8-bit +37 is 00100101, so -37 is 11011011. At 64 bits, -37 is 0xFFFFFFFFFFFFFFDB, and -29 is 0xFFFFFFFFFFFFFFE3.

x86-64 stores multi-byte values in little-endian order, as defined by the x86 architecture and retained by x86-64 for compatibility. With the least significant byte at the lowest address, a processor can read a value starting at its address and extend the read to wider sizes without changing the position of that first byte. For qword_value, the bytes from lowest to highest address are 88 77 66 55 44 33 22 11.

## D. Implementation and Results

MOV copies a value using the operand width. MOVZX loads a smaller unsigned value into a wider register and fills the new upper bits with zero. The program uses it for the byte and word. Writing ECX while loading the doubleword also clears the upper half of RCX in x86-64.

ADD, SUB and IMUL calculate the sum, difference and product. For unsigned DIV, RDX:RAX holds the dividend. The code clears RDX, loads 125 into RAX, and divides by 8. The quotient is returned in RAX and the remainder in RDX. For the signed calculation, the program loads -37 and adds 8, then stores the two's-complement result.

| Calculation | Result in memory | Expected | Debugger value shown in the supplied screenshots |
| --- | --- | ---: | ---: |
| Load byte_value with MOVZX | saved_byte | 0x2A (42) | 0x2A |
| Load word_value with MOVZX | saved_word | 0x1234 (4660) | 0x1234 |
| Load dword_value into ECX | saved_dword | 0x12345678 (305419896) | 0x12345678 |
| Load qword_value | saved_qword | 0x1122334455667788 | 0x1122334455667788 |
| 125 + 8 | res_add | 133 | 133 |
| 125 - 8 | res_sub | 117 | 117 |
| 125 * 8 | res_mul | 1000 | 1000 |
| 125 / 8, quotient | res_quot | 15 | 15 |
| 125 / 8, remainder | res_rem | 5 | 5 |
| -37 + 8 | res_signed | -29 | -29 |

The screenshots show the debugger values for the calculations and saved copies. The byte is loaded into RAX, the word into RBX, the doubleword into ECX (which also clears the upper half of RCX), and the quadword into RDX. The saved memory values remain available for inspection after those registers are reused. In particular, the division later uses RDX for its remainder, so saved_qword is checked in memory rather than expected to remain in RDX.

![SASM debugger with saved values and results](docs/screenshots/registers-and-results.png)

![SASM data-loading instructions and registers](docs/screenshots/register-loads.png)

![SASM arithmetic instructions and debugger results](docs/screenshots/arithmetic-results.png)

## E. Assemble and Run in SASM

1. Open src/numeric_inspector.asm in SASM.
2. In **Settings → Build**, select **NASM** and **x64** mode.
3. Build the program, then start the debugger.
4. Open the register and memory views and inspect the saved variables and result variables while stepping through the instructions.
5. Confirm the values against the table above. For a negative result, 0xFFFFFFFFFFFFFFE3 represents -29 as a 64-bit two's-complement integer.

## F. Reflection

I learned that the register size and the instruction used to load a value matter. MOVZX was needed for the byte and word values, while writing to ECX automatically cleared the top half of RCX. This made it easier to see how a value changes as it moves from memory into a register and back.

Division took extra care because it uses RDX:RAX for the dividend and returns its two results in different registers. In a higher-level language, those details are hidden. In assembly, I had to choose the registers and keep track of each value myself.
