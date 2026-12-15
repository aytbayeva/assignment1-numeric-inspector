# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview

For this assignment, I built a small x86-64 assembly program called `numeric_inspector.asm` using the NASM assembler inside SASM. The main idea was to get hands-on practice with how low-level programs are structured and how the CPU actually handles numbers of different sizes in memory and registers.

The goal of the Numeric Data Inspector is to show how byte, word, doubleword, and quadword values—along with both unsigned and signed integers—are stored, moved around, and used in calculations without any high-level language features or console input/output. Instead of printing anything to the screen, I checked all register states and memory addresses directly in the SASM debugger.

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
- **CPU Registers vs. Memory:** Registers (`rax`, `rbx`, `rcx`, `rdx`, `rsi`, `rdi`, etc.) are tiny, ultra-fast storage slots built directly inside the processor. Memory (RAM) is much larger and slower, used to hold variables and data outside the CPU. In x86-64, arithmetic instructions cannot operate directly between two memory locations, so values have to be loaded from memory into registers first.
- **General-Purpose Registers & Instruction Pointer:** General-purpose registers temporarily hold operands, intermediate results, and addresses during calculations (for example, `rax` and `rdx` are specifically used by `div` for the dividend, quotient, and remainder). Meanwhile, the **instruction pointer (`rip`)** keeps track of the memory address of the next instruction the CPU will fetch and execute, automatically advancing after each instruction.
