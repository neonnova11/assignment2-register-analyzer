%include "io64.inc"

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

section .text
global main

main:
    mov rbp, rsp

    ; Part 1A - Register Assignment
    mov rax, [value_a]
    mov rbx, [value_b]
    mov rcx, [value_c]
    mov al, [byte_data]
    mov dx, [word_data]

    xor eax, eax
    ret
