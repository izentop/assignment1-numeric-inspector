section .data
    byte_value    db 0x2A
    word_value    dw 0x1234
    dword_value   dd 0x12345678
    qword_value   dq 0x1122334455667788
    first_number  dq 125
    second_number dq 8
    signed_number dq -37
    
    MULTIPLIER    equ 3

section .bss
    byte_copy     resb 1
    word_copy     resw 1
    dword_copy    resd 1
    qword_copy    resq 1
    first_copy    resq 1
    second_copy   resq 1
    
    sum_result    resq 1
    diff_result   resq 1
    prod_result   resq 1
    quot_result   resq 1
    rem_result    resq 1
    signed_result resq 1

section .text
global main
main:
    mov rbp, rsp

    movzx rax, byte [byte_value]
    movzx rbx, word [word_value]
    mov   ecx, [dword_value]
    mov   rdx, [qword_value]
    mov   rsi, [first_number]
    mov   rdi, [second_number]

    mov [byte_copy],   al
    mov [word_copy],   bx
    mov [dword_copy],  ecx
    mov [qword_copy],  rdx
    mov [first_copy],  rsi
    mov [second_copy], rdi
    
    mov  r8, [qword_copy]
    cmp  r8, [qword_value]
    sete r9b 
    
    ; 125 + 8 = 133
    mov rax, [first_number]
    add rax, [second_number]
    mov [sum_result], rax

    ; 125 - 8 = 117
    mov rax, [first_number]
    sub rax, [second_number]
    mov [diff_result], rax

    ; 125 * 8 = 1000
    mov  rax, [first_number]
    imul rax, [second_number]
    mov  [prod_result], rax

    ; 125 / 8 = 15 remainder 5
    mov rax, [first_number]
    xor rdx, rdx
    div qword [second_number]
    mov [quot_result], rax
    mov [rem_result],  rdx

    ; -37 + 8 = -29
    mov rax, [signed_number]
    add rax, [second_number]
    mov [signed_result], rax

    xor rax, rax
    ret
