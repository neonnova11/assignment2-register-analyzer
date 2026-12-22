%include "io64.inc"

section .data
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234
    numbers     dq 10, 20, 30, 40, 50
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss

    direct_result       resq 1
    indirect_result     resq 1
    indexed_result      resq 1
    second_element      resq 1
    third_element       resq 1
    fifth_element       resq 1    

    zero_result         resq 1
    borrow_result       resw 1
    overflow_result     resb 1
    and_result          resb 1
    or_result           resb 1
    xor_result          resb 1
    not_result          resb 1
    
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
    ; Part 1A - Register Relationships

    ; RAX register family
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55
    mov ax, 0x1122
    mov eax, 0xAABBCCDD

    ; RBX register family
    mov rbx, 0x123456789ABCDEF0
    mov bl, 0x55
    mov bh, 0x66
    mov bx, 0x1122
    mov ebx, 0xAABBCCDD

    ; RCX register family
    mov rcx, 0x123456789ABCDEF0
    mov cl, 0x55
    mov ch, 0x66
    mov cx, 0x1122
    mov ecx, 0xAABBCCDD

    ; RDX register family
    mov rdx, 0x123456789ABCDEF0
    mov dl, 0x55
    mov dh, 0x66
    mov dx, 0x1122
    mov edx, 0xAABBCCDD
    ; Part 2A - Register and Immediate Addressing

    mov rax, rbx
    mov rcx, 100
    mov rdx, 0x1234

    ; Part 2B - Direct Memory Addressing

    mov rax, [numbers]
    mov [direct_result], rax

    ; Register Indirect Addressing

    lea rbx, [rel numbers]
    mov rax, [rbx]
    mov [indirect_result], rax

    ; Based-Indexed Addressing

    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [indexed_result], rax

    ; Displacement and Indexed Addressing

    ; Second element
    mov rax, [rbx + 8]
    mov [second_element], rax

    ; Third element
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [third_element], rax

    ; Fifth element
    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8]
    mov [fifth_element], rax
    ; Part 3A - Zero Flag (ZF)

    mov rax, 25
    sub rax, 25
    mov [zero_result], rax

    ; Part 3B and 3C - Carry Flag and Sign Flag

    mov ax, 3
    sub ax, 5
    mov [borrow_result], ax

    ; Part 3D - Overflow Flag (OF)

    mov al, 127
    add al, 1
    mov [overflow_result], al
    ; Part 4A - AND Operation

    mov al, [bit_a]
    and al, [bit_b]
    mov [and_result], al

    ; Part 4B - OR Operation

    mov al, [bit_a]
    or al, [bit_b]
    mov [or_result], al

    ; Part 4C - XOR Operation

    mov al, [bit_a]
    xor al, [bit_b]
    mov [xor_result], al

    ; Part 4D - NOT Operation

    mov al, [bit_a]
    not al
    mov [not_result], al

    xor eax, eax
    ret
