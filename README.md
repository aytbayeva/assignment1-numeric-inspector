# Assignment 1: Numeric Data Inspector

## A. Project Overview

This is a small x86-64 NASM program for Assignment 1. The goal is to practice how different integer types are stored in memory, loaded into CPU registers, and used in basic arithmetic operations.

The program declares several variables in `.data`, copies them into registers and then into `.bss` variables, and runs addition, subtraction, multiplication, unsigned division, and signed addition. As required in the assignment, there is no console input/output — I checked all values and results directly in the SASM debugger.

## B. Environment and Program Structure

I wrote and tested the program in SASM IDE using NASM (Intel syntax) in x64 (x86-64) mode.

- `section .data` holds initialized variables and constants that already have values when the program starts.
- `section .bss` reserves empty space in memory (`resq`) for the copied values and arithmetic results.
- `section .text` contains the actual assembly instructions.

The entry point is `global main` and `main:`. `global main` makes the `main` label visible to the linker. Because SASM builds the program with the C runtime, the runtime handles startup and calls `main` (unlike standalone Linux assembly without libc, which uses `_start`). At the end, `xor eax, eax` sets the return code to `0` and `ret` exits `main`.

Registers are small, very fast storage slots inside the CPU itself, while memory (RAM) is outside the CPU and holds variables at addresses (accessed with brackets like `[first_number]`). General-purpose registers like `RAX`, `RBX`, `RCX`, `RDX`, `RSI`, and `RDI` are used to hold values and do calculations, while `RIP` (the instruction pointer) keeps track of which instruction runs next.

## C. Data Representation

Here are the variables and constant declared in `section .data`:

| Variable | Directive | Size | Initial value |
| --- | --- | --- | --- |
| `byte_value` | `db` | 1 byte (8 bits) | `0x2A` (42) |
| `word_value` | `dw` | 2 bytes (16 bits) | `0x1234` (4660) |
| `dword_value` | `dd` | 4 bytes (32 bits) | `0x12345678` (305419896) |
| `qword_value` | `dq` | 8 bytes (64 bits) | `0x1122334455667788` |
| `first_number` | `dq` | 8 bytes (64 bits) | `125` |
| `second_number` | `dq` | 8 bytes (64 bits) | `8` |
| `signed_number` | `dq` | 8 bytes (64 bits) | `-37` |

- `db`, `dw`, `dd`, and `dq` stand for define byte (1 byte), word (2 bytes), doubleword (4 bytes), and quadword (8 bytes).
- `MULTIPLIER equ 3` is a constant, not a variable. Variables take up space in memory, while `equ` just tells NASM to replace `MULTIPLIER` with `3` during assembly without using any memory at runtime.

### Binary and Hexadecimal Examples
- `42` in decimal = `101010` in binary (`00101010` in 8 bits) = `0x2A` in hex.
- `125` in decimal = `01111101` in 8-bit binary = `0x7D` in hex.
- `8` in decimal = `00001000` in 8-bit binary = `0x08` in hex.

### Signed Integers (Two's Complement)
Unsigned integers can only be `0` or positive, while signed integers use two's complement representation so they can also represent negative values (`0` in the most significant bit means non-negative, `1` means negative). To negate a number in two's complement: take the positive number in binary, flip all the bits, and add `1`.
- For example, in 8 bits `+37` is `00100101`, flipped is `11011010`, plus `1` is `11011011` (`-37`).
- In 64 bits, `-37` is `0xFFFFFFFFFFFFFFDB`. When we add `8`, we get `-29`, which is `0xFFFFFFFFFFFFFFE3`.

### Little-Endian Representation of `qword_value`
x86-64 uses little-endian byte order for compatibility with earlier x86 processors. In this format, the least significant byte is stored at the lowest memory address. For `qword_value = 0x1122334455667788`, the bytes in memory from lowest address to highest address are:

`88 77 66 55 44 33 22 11` (so `[addr+0] = 0x88`, `[addr+1] = 0x77`, ..., `[addr+7] = 0x11`).

## D. Implementation and Results

### Instructions Used
- Data transfer: `MOV` copies data when both operands are the same size. `MOVZX` is used for `byte_value` and `word_value` so that the smaller value is copied into a 64-bit register (`RAX`, `RBX`) and all upper bits are filled with zeros. For `dword_value`, `mov ecx, [dword_value]` loads 32 bits into `ECX`, which in x86-64 automatically clears the upper 32 bits of `RCX`.
- Arithmetic: `ADD`, `SUB`, and `IMUL` calculate `125 + 8`, `125 - 8`, and `125 * 8`. For unsigned `DIV`, the CPU divides `RDX:RAX` by the divisor, so I cleared `RDX` with `xor edx, edx`, put `125` in `RAX`, and divided by `RBX` (`8`). After `DIV`, the quotient is in `RAX` and the remainder is in `RDX`. For the signed part, `ADD` adds `second_number` (`8`) to `signed_number` (`-37`) and saves `-29` to `res_signed`.

### Expected vs. Actual Results

| Operation | Variable / Register | Expected | Actual in SASM |
| --- | --- | --- | --- |
| Load `byte_value` (`MOVZX`) | `saved_byte` | `0x2A` (42) | `0x2a` |
| Load `word_value` (`MOVZX`) | `saved_word` | `0x1234` (4660) | `0x1234` |
| Load `dword_value` (`MOV`) | `saved_dword` / `RCX` | `0x12345678` (305419896) | `0x12345678` |
| Load `qword_value` (`MOV`) | `saved_qword` | `0x1122334455667788` | `0x1122334455667788` |
| Load `first_number` (`MOV`) | `saved_first` / `RSI` | `125` (`0x7D`) | `0x7d` (`125` in `RSI`) |
| Load `second_number` (`MOV`) | `saved_second` / `RDI` | `8` (`0x08`) | `0x8` (`8` in `RDI`) |
| Addition (`125 + 8`) | `res_add` | `133` | `133` |
| Subtraction (`125 - 8`) | `res_sub` | `117` | `117` |
| Multiplication (`125 * 8`) | `res_mul` | `1000` | `1000` |
| Division quotient (`125 / 8`) | `res_quot` | `15` | `15` |
| Division remainder (`125 % 8`) | `res_rem` / `RDX` | `5` | `5` (`0x5` in `RDX`) |
| Signed addition (`-37 + 8`) | `res_signed` | `-29` | `-29` |

### Screenshots

The following screenshots show the program running in SASM and the verification of register values and arithmetic results.

**1. Register values and arithmetic results**

![Register values and arithmetic results](docs/screenshots/registers-and-results.png)

**2. Data loading and register operations**

![Data loading and register operations](docs/screenshots/register-loads.png)

**3. Arithmetic instructions and verification**

![Arithmetic instructions and verification](docs/screenshots/arithmetic-results.png)

## E. Instructions to Assemble and Run

1. Open `src/numeric_inspector.asm` in SASM.
2. Go to Settings -> Build, pick NASM as the assembler and x64 mode.
3. Click Build -> Build to make sure there are no errors.
4. Put a breakpoint on `ret` at the end of `main` and click Debug -> Debug (or press `F5`).
5. Check the Registers panel on the right and use the GDB command line at the bottom (`p/d` and `p/x`) to inspect the variables in `.bss`.

## F. Reflection

I learned that register sizes and the exact load instruction really matter in assembly. Using `MOVZX` was necessary for `byte_value` and `word_value` so old bits wouldn't stay in the register, while writing to `ECX` automatically cleared the upper half of `RCX`.

Division was the trickiest part because `DIV` uses `RDX:RAX` together and puts the quotient and remainder into two different registers. In high-level languages like C++ or Python you just write `/` or `%` and don't think about it, whereas in assembly you have to track every register, bit width, and memory variable yourself.

## Data Representation Analysis (Questions 1–10)

1. Binary, decimal, and hexadecimal: They have different bases: binary uses 2 digits (`0`, `1`), decimal uses 10 (`0–9`), and hexadecimal uses 16 (`0–9`, `A–F`). One hex digit equals 4 binary bits, which makes hex much shorter to write than binary.
2. Convert 42 to binary and hex: `42 = 32 + 8 + 2`, so in binary it is `101010` (or `00101010` in 8 bits), and in hex it is `0x2A`.
3. Bit sizes: Byte = 8 bits, word = 16 bits, doubleword = 32 bits, quadword = 64 bits.
4. Signed vs. unsigned integers: Unsigned integers only store `0` and positive numbers (for 8 bits, `0` to `255`). Signed integers use two's complement representation. The most significant bit helps determine the sign: `0` represents a non-negative number and `1` represents a negative number (for 8 bits, `-128` to `127`).
5. Negative integers in two's complement: Write the positive number in binary, invert all bits (`0` to `1` and `1` to `0`), and add `1`. For `-37` in 64 bits, `+37` (`0x25`) becomes `0xFFFFFFFFFFFFFFDB`.
6. Why x86-64 uses little-endian: x86-64 uses little-endian byte order for compatibility with earlier x86 processors. In this format, the least significant byte is stored at the lowest memory address. This makes it easy to identify the byte order when inspecting memory. For `qword_value = 0x1122334455667788`, the bytes in memory go in reverse order: `88 77 66 55 44 33 22 11`.
7. CPU register vs. memory location: A register is inside the CPU, very fast, and small (64 bits), accessed by name like `RAX`. A memory location is in RAM outside the CPU, slower to access, much larger in total size, and accessed by an address.
8. What happens with `MOVZX` into a 64-bit register: It copies the smaller value (8 or 16 bits) into the bottom bits of the 64-bit register and fills the rest of the upper bits with `0`.
9. Difference between `MOV` and `MOVZX`: `MOV` copies values of the same size, while `MOVZX` takes a smaller unsigned value and zero-extends it to fit a larger register.
10. Instruction pointer and general-purpose registers: The instruction pointer (`RIP`) stores the address of the next instruction the CPU will run, controlling the flow of the program. General-purpose registers (`RAX`, `RBX`, etc.) store the actual data, addresses, and math results while instructions run.
