# Assignment 1: Numeric Data Inspector (x86-64 NASM)

## A. Project Overview

For this assignment, I built a small x86-64 assembly program called `numeric_inspector.asm` using the NASM assembler inside SASM. The main idea was to get hands-on practice with how low-level programs are structured and how the CPU actually handles numbers of different sizes in memory and registers.

The goal of the Numeric Data Inspector is to show how byte, word, doubleword, and quadword values—along with both unsigned and signed integers—are stored, moved around, and used in calculations without any high-level language features or console input/output. Instead of printing anything to the screen, I checked all register states and memory addresses directly in the SASM debugger.

In short, the program does the following:
- Declares initialized variables (`db`, `dw`, `dd`, `dq`) and a constant (`equ`) in `.data`, and reserves space (`resq`) in `.bss`.
- Loads values from memory into 64-bit registers using `MOV` and `MOVZX` (for zero extension), then saves them back to separate memory variables.
- Runs basic arithmetic (`ADD`, `SUB`, `IMUL`, `DIV` for quotient and remainder) on positive numbers, plus one signed addition (`-37 + 8 = -29`).
- Confirms every loaded value and calculation result using SASM's register view and GDB memory inspection.
