section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37
    MULTIPLIER      equ 3

section .bss
    saved_byte      resq 1
    saved_word      resq 1
    saved_dword     resq 1
    saved_qword     resq 1
    saved_first     resq 1
    saved_second    resq 1

    res_add         resq 1
    res_sub         resq 1
    res_mul         resq 1
    res_quot        resq 1
    res_rem         resq 1
    res_signed      resq 1

section .text
    global main

main:
    ; load values into registers and save to memory
    movzx rax, byte [byte_value]
    mov [saved_byte], rax

    movzx rbx, word [word_value]
    mov [saved_word], rbx

    mov ecx, [dword_value]
    mov [saved_dword], rcx

    mov rdx, [qword_value]
    mov [saved_qword], rdx

    mov rsi, [first_number]
    mov [saved_first], rsi

    mov rdi, [second_number]
    mov [saved_second], rdi

    ; addition: 125 + 8
    mov rax, [first_number]
    add rax, [second_number]
    mov [res_add], rax

    ; subtraction: 125 - 8
    mov rax, [first_number]
    sub rax, [second_number]
    mov [res_sub], rax

    ; multiplication: 125 * 8
    mov rax, [first_number]
    imul rax, [second_number]
    mov [res_mul], rax

    ; unsigned division: 125 / 8
    mov rax, [first_number]
    xor rdx, rdx
    mov rbx, [second_number]
    div rbx
    mov [res_quot], rax
    mov [res_rem], rdx

    ; signed addition: -37 + 8
    mov rax, [signed_number]
    add rax, [second_number]
    mov [res_signed], rax

    xor eax, eax
    ret
