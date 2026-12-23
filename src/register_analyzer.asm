%include "io64.inc"

section .data
    ; Part 1A - General-Purpose Registers
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; Part 2B - Array of 64-bit integers
    numbers     dq 10, 20, 30, 40, 50

    ; Part 4 - Bitwise Operations
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ; Memory addressing results
    direct_result       resq 1
    indirect_result     resq 1
    indexed_result      resq 1
    second_element      resq 1
    third_element       resq 1
    fifth_element       resq 1

    ; Processor flag experiment results
    zero_result         resq 1
    borrow_result       resw 1
    overflow_result     resb 1

    ; Bitwise operation results
    and_result          resb 1
    or_result           resb 1
    xor_result          resb 1
    not_result          resb 1

section .text
global main

main:
    push rbp
    mov rbp, rsp
    push rbx

    ; ==========================================
    ; Part 1A - Register Assignment
    ; ==========================================

    mov rax, [value_a]      ; Load 64-bit value 100
    mov rbx, [value_b]      ; Load 64-bit value 250
    mov rcx, [value_c]      ; Load 64-bit value 500
    mov al, [byte_data]     ; Load 8-bit value
    mov dx, [word_data]     ; Load 16-bit value

    ; ==========================================
    ; Part 1A - Register Relationships
    ; ==========================================

    ; RAX register family
    mov rax, 0x123456789ABCDEF0
    mov al, 0x55            ; Modify lowest 8 bits
    mov ax, 0x1122          ; Modify lowest 16 bits
    mov eax, 0xAABBCCDD     ; Clear upper 32 bits

    ; RBX register family
    mov rbx, 0x123456789ABCDEF0
    mov bl, 0x55            ; Modify lowest 8 bits
    mov bh, 0x66            ; Modify bits 8-15
    mov bx, 0x1122          ; Modify lowest 16 bits
    mov ebx, 0xAABBCCDD     ; Clear upper 32 bits

    ; RCX register family
    mov rcx, 0x123456789ABCDEF0
    mov cl, 0x55            ; Modify lowest 8 bits
    mov ch, 0x66            ; Modify bits 8-15
    mov cx, 0x1122          ; Modify lowest 16 bits
    mov ecx, 0xAABBCCDD     ; Clear upper 32 bits

    ; RDX register family
    mov rdx, 0x123456789ABCDEF0
    mov dl, 0x55            ; Modify lowest 8 bits
    mov dh, 0x66            ; Modify bits 8-15
    mov dx, 0x1122          ; Modify lowest 16 bits
    mov edx, 0xAABBCCDD     ; Clear upper 32 bits

    ; Part 1B - Special-Purpose Registers
    ; Observe RIP, RSP and RFLAGS in SASM debugger

    ; ==========================================
    ; Part 2A - Register and Immediate Addressing
    ; ==========================================

    mov rax, rbx            ; Register addressing
    mov rcx, 100            ; Immediate addressing
    mov rdx, 0x1234         ; Immediate addressing

    ; ==========================================
    ; Part 2B - Memory Addressing
    ; ==========================================

    ; Task 1 - Direct Memory Addressing
    mov rax, [numbers]      ; Load first element (10)
    mov [direct_result], rax

    ; Task 2 - Register Indirect Addressing
    lea rbx, [rel numbers]  ; Load array address
    mov rax, [rbx]          ; Load first element (10)
    mov [indirect_result], rax

    ; Task 3 - Based-Indexed Addressing
    mov rcx, 2              ; Set array index
    mov rax, [rbx + rcx*8]  ; Load numbers[2] = 30
    mov [indexed_result], rax

    ; Task 4 - Displacement and Indexed Addressing

    ; Second element: numbers[1] = 20
    mov rax, [rbx + 8]
    mov [second_element], rax

    ; Third element: numbers[2] = 30
    mov rcx, 1
    mov rax, [rbx + rcx*8 + 8]
    mov [third_element], rax

    ; Fifth element: numbers[4] = 50
    mov rcx, 3
    mov rax, [rbx + rcx*8 + 8]
    mov [fifth_element], rax

    ; ==========================================
    ; Part 3 - Processor Flags
    ; ==========================================

    ; Part 3A - Zero Flag (ZF)
    mov rax, 25
    sub rax, 25             ; Result = 0, ZF = 1
    mov [zero_result], rax

    ; Part 3B and 3C - Carry and Sign Flags
    mov ax, 3
    sub ax, 5               ; Result = 0xFFFE
                            ; CF = 1, SF = 1
    mov [borrow_result], ax

    ; Part 3D - Overflow Flag (OF)
    mov al, 127
    add al, 1               ; Result = 0x80
                            ; OF = 1, SF = 1
    mov [overflow_result], al

    ; ==========================================
    ; Part 4 - Bitwise Operations
    ; ==========================================

    ; Part 4A - AND Operation
    mov al, [bit_a]
    and al, [bit_b]         ; Result = 0x0C
    mov [and_result], al

    ; Part 4B - OR Operation
    mov al, [bit_a]
    or al, [bit_b]          ; Result = 0x3F
    mov [or_result], al

    ; Part 4C - XOR Operation
    mov al, [bit_a]
    xor al, [bit_b]         ; Result = 0x33
    mov [xor_result], al

    ; Part 4D - NOT Operation
    mov al, [bit_a]
    not al                  ; Result = 0xC3
                            ; Flags remain unchanged
    mov [not_result], al

    ; ==========================================
    ; Program Exit
    ; ==========================================

    pop rbx                 ; Restore RBX
    pop rbp                 ; Restore RBP
    xor eax, eax            ; Return 0
    ret
