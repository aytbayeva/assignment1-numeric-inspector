bits 64
default rel

section .data
    byte_value    db 0x2A
    word_value    dw 0x1234
    dword_value   dd 0x12345678
    qword_value   dq 0x1122334455667788
    first_number  dq 125
    second_number dq 8
    signed_number dq -37
    MULTIPLIER equ 3

section .bss
    saved_byte   resq 1
    saved_word   resq 1
    saved_dword  resq 1
    saved_qword  resq 1
    saved_first  resq 1
    saved_second resq 1
    res_add      resq 1
    res_sub      resq 1
    res_mul      resq 1
    res_quot     resq 1
    res_rem      resq 1
    res_signed   resq 1

section .text
global main
main:
    ; Load source values into registers with the required widths.
    movzx r8, byte [byte_value]
    movzx r9, word [word_value]
    mov r10d, dword [dword_value] ; Writing R10D clears the high 32 bits of R10.
    mov r11, qword [qword_value]
    mov rcx, qword [first_number]
    mov rdx, qword [second_number]

    ; Copy loaded register values into separate memory slots.
    mov [saved_byte], r8
    mov [saved_word], r9
    mov [saved_dword], r10
    mov [saved_qword], r11
    mov [saved_first], rcx
    mov [saved_second], rdx

    mov rax, rcx
    add rax, rdx
    mov [res_add], rax

    mov rax, rcx
    sub rax, rdx
    mov [res_sub], rax

    mov rax, rcx
    imul rax, rdx
    mov [res_mul], rax

    ; DIV divides RDX:RAX by the register operand.
    mov rax, rcx
    xor edx, edx
    div r11
    mov [res_quot], rax
    mov [res_rem], rdx

    mov rax, rcx
    mov r10, [signed_number]
    mov r12, [second_number]
    add r10, r12
    mov [res_signed], r10

    xor eax, eax
    ret

%ifidn __OUTPUT_FORMAT__, elf64
section .note.GNU-stack noalloc noexec nowrite progbits
%endif

