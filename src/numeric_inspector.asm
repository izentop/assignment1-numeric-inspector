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
