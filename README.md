# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview

For this assignment, I built a small x86-64 assembly program called `numeric_inspector.asm` using the NASM assembler inside SASM. The main idea was to get hands on practice with how low-level programs are structured and how the CPU actually handles numbers of different sizes in memory and registers.

The goal of the Numeric Data Inspector is to show how byte, word, double word, and quadword values along with both unsigned and signed integers—are stored, moved around, and used in calculations without any high level language features or console input/output. Instead of printing anything to the screen, I checked all register states and memory addresses directly in the SASM debugger.

In short, the program does the following:
- Declares initialized variables (`db`, `dw`, `dd`, `dq`) and a constant (`equ`) in `.data`, and reserves space (`resq`) in `.bss`.
- Loads values from memory into 64-bit registers using `MOV` and `MOVZX` (for zero extension), then saves them back to separate memory variables.
- Runs basic arithmetic (`ADD`, `SUB`, `IMUL`, `DIV` for quotient and remainder) on positive numbers, plus one signed addition (`-37 + 8 = -29`).
- Confirms every loaded value and calculation result using SASM's register view and GDB memory inspection.

## B. Environment and Program Structure

### Development Environment
I wrote, assembled, and debugged the program in **SASM (SimpleASM)** on Linux using the **NASM** assembler configured for **x86-64** mode with **Intel syntax**. SASM also provides an integrated **GDB** debugger, which I used to step through instructions and inspect register and memory values directly.

### NASM Program Sections
The source file is organized into three standard sections:
- **`section .data`** — stores initialized variables whose values are known at compile time (such as `byte_value`, `first_number`, and `signed_number`), as well as assembly-time constants like `MULTIPLIER equ 3`.
- **`section .bss`** — reserves memory for uninitialized variables (using `resq 1`) that get their values while the program is running, such as `saved_byte` and arithmetic results (`res_add`, `res_sub`, etc.).
- **`section .text`** — holds the actual executable machine instructions.

### Program Entry Point
The program starts executing at the `main:` label. Declaring `global main` makes this label visible to the linker/C runtime used by SASM so it knows where execution should begin. At the end of `main`, `xor eax, eax` sets the return code to `0` and `ret` exits cleanly.

### Role of CPU Registers and Memory
- **CPU Registers vs. Memory:** Registers (`rax`, `rbx`, `rcx`, `rdx`, `rsi`, `rdi`, etc.) are tiny, ultra fast storage slots built directly inside the processor. Memory (RAM) is much larger and slower, used to hold variables and data outside the CPU. In x86-64, arithmetic instructions cannot operate directly between two memory locations, so values have to be loaded from memory into registers first.
- **General-Purpose Registers & Instruction Pointer:** General purpose registers temporarily hold operands, intermediate results, and addresses during calculations (for example, `rax` and `rdx` are specifically used by `div` for the dividend, quotient, and remainder). Meanwhile, the **instruction pointer (`rip`)** keeps track of the memory address of the next instruction the CPU will fetch and execute, automatically advancing after each instruction.

## C. Data Representation

### Declared Variables, Data Types, and Constants
In NASM, each data directive allocates a specific number of bytes in `.data`:
- `db` (Define Byte): 1 byte (8 bits). Used for `byte_value` (`0x2A`, 1 byte).
- `dw` (Define Word): 2 bytes (16 bits). Used for `word_value` (`0x1234`, 2 bytes).
- `dd` (Define Doubleword): 4 bytes (32 bits). Used for `dword_value` (`0x12345678`, 4 bytes).
- `dq` (Define Quadword): 8 bytes (64 bits). Used for `qword_value`, `first_number`, `second_number`, and `signed_number` (8 bytes each).

**Variable vs. Constant:** A variable (declared with `db`, `dw`, `dd`, `dq`) occupies actual space in memory and its value can change while the program runs. A constant (declared with `MULTIPLIER equ 3`) does not take up any memory at runtime; NASM simply replaces the name with the number `3` during assembly, so it cannot be modified.

### Number Systems and Selected Values
- **Decimal (base 10)** uses digits `0-9` and is what humans normally read.
- **Binary (base 2)** uses only `0` and `1`, matching the two voltage states inside CPU hardware.
- **Hexadecimal (base 16)** uses `0-9` and `A-F`. Since one hex digit equals exactly 4 binary bits, it is a compact way to read and write binary values.

Converting decimal `42` to binary and hex:
- **Decimal:** `42`
- **Binary:** `00101010` (8-bit) / `101010`
- **Hexadecimal:** `0x2A`

Representations of key values from `.data`:

| Variable | Decimal | Hexadecimal | Binary (8-bit / 64-bit note) |
| :--- | :--- | :--- | :--- |
| `byte_value` | 42 | `0x2A` | `00101010` |
| `word_value` | 4660 | `0x1234` | `00010010 00110100` |
| `first_number` | 125 | `0x7D` | `01111101` (64-bit padded) |
| `second_number` | 8 | `0x08` | `00001000` (64-bit padded) |
| `signed_number` | -37 | `0xFFFFFFFFFFFFFFDB` | Two's complement of `37` |

### Signed vs. Unsigned Integers (Two's Complement)
An **unsigned integer** uses all of its bits to represent non-negative values (`0` and above). A **signed integer** reserves the most significant bit (MSB) as the sign indicator (`0` for positive or zero, `1` for negative).

Negative integers are stored using **two's complement**:
1. Take the binary representation of the positive number.
2. Invert all the bits (flip `0` to `1` and `1` to `0`).
3. Add `1` to the result.

For example, in 8-bit form, `+37` is `00100101`. Inverting the bits gives `11011010`, and adding `1` gives `11011011` (`0xDB`). Extended to 64 bits for `dq`, `-37` is stored as `0xFFFFFFFFFFFFFFDB`.

### Little-Endian Representation of `qword_value`
x86-64 processors use **little-endian** byte ordering, meaning the least significant byte (LSB) is placed at the lowest memory address and the most significant byte (MSB) at the highest address. This makes it easier for the CPU to read the same memory address as a byte, word, doubleword, or quadword without changing the pointer, and simplifies multi-byte arithmetic.

For `qword_value = 0x1122334455667788`, the 8 bytes are stored in memory in this order (from lowest address to highest):

```text
Address offset:  +0    +1    +2    +3    +4    +5    +6    +7
Byte in memory:  88    77    66    55    44    33    22    11
